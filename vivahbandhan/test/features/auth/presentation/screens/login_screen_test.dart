import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:vivahbandhan/features/auth/presentation/providers/auth_provider.dart';
import 'package:vivahbandhan/features/auth/domain/repositories/auth_repository_interface.dart';
import 'package:vivahbandhan/features/auth/presentation/screens/login_screen.dart';

// =============================================================================
// Mocks
// =============================================================================

class MockAuthRepository extends Mock implements IAuthRepository {}

// =============================================================================
// Helpers
// =============================================================================

/// Wraps [LoginScreen] in the minimal widget tree needed for testing:
/// MaterialApp (for Navigator, Theme), ProviderScope (for Riverpod).
Widget createLoginScreen({
  List<Override> overrides = const [],
}) {
  return ProviderScope(
    overrides: overrides,
    child: MaterialApp(
      home: const LoginScreen(),
      routes: {
        '/register': (_) => const Scaffold(body: Text('Register Screen')),
        '/otp-verification': (_) =>
            const Scaffold(body: Text('OTP Verification')),
      },
    ),
  );
}

void main() {
  late MockAuthRepository mockAuthRepo;

  setUp(() {
    mockAuthRepo = MockAuthRepository();
  });

  // ===========================================================================
  // Rendering
  // ===========================================================================

  group('LoginScreen rendering', () {
    testWidgets('renders the app name / branding text', (tester) async {
      await tester.pumpWidget(createLoginScreen(
        overrides: [
          authRepositoryProvider.overrideWithValue(mockAuthRepo),
        ],
      ));
      await tester.pumpAndSettle();

      expect(find.text('VivahBandhan'), findsOneWidget);
    });

    testWidgets('renders both Phone Login and Email Login tabs', (tester) async {
      await tester.pumpWidget(createLoginScreen(
        overrides: [
          authRepositoryProvider.overrideWithValue(mockAuthRepo),
        ],
      ));
      await tester.pumpAndSettle();

      expect(find.text('Phone Login'), findsOneWidget);
      expect(find.text('Email Login'), findsOneWidget);
    });

    testWidgets('renders Sign in with Google button', (tester) async {
      await tester.pumpWidget(createLoginScreen(
        overrides: [
          authRepositoryProvider.overrideWithValue(mockAuthRepo),
        ],
      ));
      await tester.pumpAndSettle();

      expect(find.text('Sign in with Google'), findsOneWidget);
    });

    testWidgets('renders OR divider', (tester) async {
      await tester.pumpWidget(createLoginScreen(
        overrides: [
          authRepositoryProvider.overrideWithValue(mockAuthRepo),
        ],
      ));
      await tester.pumpAndSettle();

      expect(find.text('OR'), findsOneWidget);
    });

    testWidgets('renders "New user?" and "Register here" text', (tester) async {
      await tester.pumpWidget(createLoginScreen(
        overrides: [
          authRepositoryProvider.overrideWithValue(mockAuthRepo),
        ],
      ));
      await tester.pumpAndSettle();

      expect(find.text('New user? '), findsOneWidget);
      expect(find.text('Register here'), findsOneWidget);
    });
  });

  // ===========================================================================
  // Phone tab
  // ===========================================================================

  group('LoginScreen - Phone tab', () {
    testWidgets('phone tab is shown by default with phone input', (tester) async {
      await tester.pumpWidget(createLoginScreen(
        overrides: [
          authRepositoryProvider.overrideWithValue(mockAuthRepo),
        ],
      ));
      await tester.pumpAndSettle();

      // Phone tab is the default (index 0)
      expect(find.text('Send OTP'), findsOneWidget);
    });

    testWidgets('phone tab shows +91 prefix', (tester) async {
      await tester.pumpWidget(createLoginScreen(
        overrides: [
          authRepositoryProvider.overrideWithValue(mockAuthRepo),
        ],
      ));
      await tester.pumpAndSettle();

      expect(find.text('+91  '), findsOneWidget);
    });

    testWidgets('phone tab shows Phone Number label', (tester) async {
      await tester.pumpWidget(createLoginScreen(
        overrides: [
          authRepositoryProvider.overrideWithValue(mockAuthRepo),
        ],
      ));
      await tester.pumpAndSettle();

      expect(find.text('Phone Number'), findsOneWidget);
    });
  });

  // ===========================================================================
  // Email tab
  // ===========================================================================

  group('LoginScreen - Email tab', () {
    testWidgets('switching to email tab shows email and password fields',
        (tester) async {
      await tester.pumpWidget(createLoginScreen(
        overrides: [
          authRepositoryProvider.overrideWithValue(mockAuthRepo),
        ],
      ));
      await tester.pumpAndSettle();

      // Tap on the Email Login tab
      await tester.tap(find.text('Email Login'));
      await tester.pumpAndSettle();

      expect(find.text('Email'), findsOneWidget);
      expect(find.text('Password'), findsOneWidget);
      expect(find.text('Login'), findsOneWidget);
    });

    testWidgets('email tab shows Forgot Password link', (tester) async {
      await tester.pumpWidget(createLoginScreen(
        overrides: [
          authRepositoryProvider.overrideWithValue(mockAuthRepo),
        ],
      ));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Email Login'));
      await tester.pumpAndSettle();

      expect(find.text('Forgot Password?'), findsOneWidget);
    });
  });

  // ===========================================================================
  // Navigation
  // ===========================================================================

  group('LoginScreen - Navigation', () {
    testWidgets('tapping "Register here" navigates to register screen',
        (tester) async {
      await tester.pumpWidget(createLoginScreen(
        overrides: [
          authRepositoryProvider.overrideWithValue(mockAuthRepo),
        ],
      ));
      await tester.pumpAndSettle();

      // Scroll down to ensure "Register here" is visible
      await tester.scrollUntilVisible(
        find.text('Register here'),
        100,
        scrollable: find.byType(Scrollable).first,
      );

      await tester.tap(find.text('Register here'));
      await tester.pumpAndSettle();

      // Verify navigation happened
      expect(find.text('Register Screen'), findsOneWidget);
    });
  });

  // ===========================================================================
  // Sign in subtitle
  // ===========================================================================

  group('LoginScreen - Subtitle', () {
    testWidgets('shows "Sign in to continue" subtitle', (tester) async {
      await tester.pumpWidget(createLoginScreen(
        overrides: [
          authRepositoryProvider.overrideWithValue(mockAuthRepo),
        ],
      ));
      await tester.pumpAndSettle();

      expect(find.text('Sign in to continue'), findsOneWidget);
    });
  });
}
