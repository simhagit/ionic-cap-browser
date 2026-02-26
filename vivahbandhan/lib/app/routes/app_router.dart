import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:vivahbandhan/app/routes/app_shell.dart';
import 'package:vivahbandhan/features/auth/presentation/screens/login_screen.dart';
import 'package:vivahbandhan/features/auth/presentation/screens/onboarding_screen.dart';
import 'package:vivahbandhan/features/auth/presentation/screens/otp_verification_screen.dart';
import 'package:vivahbandhan/features/auth/presentation/screens/register_screen.dart';
import 'package:vivahbandhan/features/auth/presentation/screens/splash_screen.dart';

// ---------------------------------------------------------------------------
// Auth state provider -- streams Firebase Auth state changes
// ---------------------------------------------------------------------------

final authStateProvider = StreamProvider<User?>((ref) {
  return FirebaseAuth.instance.authStateChanges();
});

// ---------------------------------------------------------------------------
// Router provider
// ---------------------------------------------------------------------------

final appRouterProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: '/splash',
    debugLogDiagnostics: true,
    refreshListenable: _GoRouterRefreshStream(
      FirebaseAuth.instance.authStateChanges(),
    ),
    redirect: (BuildContext context, GoRouterState state) {
      final isLoggedIn = authState.valueOrNull != null;
      final isLoading = authState.isLoading;
      final currentPath = state.matchedLocation;

      // While auth state is loading, stay on splash
      if (isLoading) {
        return currentPath == '/splash' ? null : '/splash';
      }

      // Public routes that don't require authentication
      final publicRoutes = [
        '/splash',
        '/onboarding',
        '/login',
        '/register',
        '/otp-verification',
      ];

      final isOnPublicRoute = publicRoutes.contains(currentPath);

      // If not logged in and not on a public route, send to login
      if (!isLoggedIn) {
        return isOnPublicRoute ? null : '/login';
      }

      // If logged in and on a public route (login/register etc.), send to home
      if (isLoggedIn && isOnPublicRoute) {
        return '/home';
      }

      // No redirect needed
      return null;
    },
    routes: [
      // ------------------------------------------------------------------
      // Standalone routes (no bottom navigation bar)
      // ------------------------------------------------------------------
      GoRoute(
        path: '/splash',
        name: 'splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        name: 'onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        name: 'register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/otp-verification',
        name: 'otp-verification',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return OtpVerificationScreen(
            phoneNumber: extra?['phoneNumber'] as String? ?? '',
            verificationId: extra?['verificationId'] as String? ?? '',
          );
        },
      ),

      // ------------------------------------------------------------------
      // Shell route -- wraps tabs in the bottom navigation bar
      // ------------------------------------------------------------------
      ShellRoute(
        builder: (context, state, child) => AppShell(child: child),
        routes: [
          GoRoute(
            path: '/home',
            name: 'home',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: _PlaceholderScreen(name: 'Home / Dashboard'),
            ),
          ),
          GoRoute(
            path: '/search',
            name: 'search',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: _PlaceholderScreen(name: 'Search'),
            ),
          ),
          GoRoute(
            path: '/matches',
            name: 'matches',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: _PlaceholderScreen(name: 'Daily Recommendations'),
            ),
          ),
          GoRoute(
            path: '/interests',
            name: 'interests',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: _PlaceholderScreen(name: 'Interests'),
            ),
          ),
          GoRoute(
            path: '/chat',
            name: 'chat',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: _PlaceholderScreen(name: 'Chat List'),
            ),
          ),
        ],
      ),

      // ------------------------------------------------------------------
      // Profile routes
      // ------------------------------------------------------------------
      GoRoute(
        path: '/profile/create',
        name: 'profile-create',
        builder: (context, state) =>
            const _PlaceholderScreen(name: 'Create Profile'),
      ),
      GoRoute(
        path: '/profile/edit',
        name: 'profile-edit',
        builder: (context, state) =>
            const _PlaceholderScreen(name: 'Edit Profile'),
      ),
      GoRoute(
        path: '/profile/photos',
        name: 'profile-photos',
        builder: (context, state) =>
            const _PlaceholderScreen(name: 'Photo Upload'),
      ),
      GoRoute(
        path: '/profile/horoscope',
        name: 'profile-horoscope',
        builder: (context, state) =>
            const _PlaceholderScreen(name: 'Horoscope Details'),
      ),
      GoRoute(
        path: '/profile/family',
        name: 'profile-family',
        builder: (context, state) =>
            const _PlaceholderScreen(name: 'Family Details'),
      ),
      GoRoute(
        path: '/profile/:id',
        name: 'profile-view',
        builder: (context, state) {
          final profileId = state.pathParameters['id']!;
          return _PlaceholderScreen(
            name: 'View Profile',
            extra: 'Profile ID: $profileId',
          );
        },
      ),

      // ------------------------------------------------------------------
      // Search nested routes
      // ------------------------------------------------------------------
      GoRoute(
        path: '/search/results',
        name: 'search-results',
        builder: (context, state) =>
            const _PlaceholderScreen(name: 'Search Results'),
      ),
      GoRoute(
        path: '/search/saved',
        name: 'search-saved',
        builder: (context, state) =>
            const _PlaceholderScreen(name: 'Saved Searches'),
      ),

      // ------------------------------------------------------------------
      // Matches nested routes
      // ------------------------------------------------------------------
      GoRoute(
        path: '/matches/mutual',
        name: 'matches-mutual',
        builder: (context, state) =>
            const _PlaceholderScreen(name: 'Mutual Matches'),
      ),
      GoRoute(
        path: '/matches/near-me',
        name: 'matches-near-me',
        builder: (context, state) =>
            const _PlaceholderScreen(name: 'Near Me'),
      ),
      GoRoute(
        path: '/matches/kundali/:profileId',
        name: 'matches-kundali',
        builder: (context, state) {
          final profileId = state.pathParameters['profileId']!;
          return _PlaceholderScreen(
            name: 'Kundali Match',
            extra: 'Profile ID: $profileId',
          );
        },
      ),

      // ------------------------------------------------------------------
      // Interests nested routes
      // ------------------------------------------------------------------
      GoRoute(
        path: '/interests/received',
        name: 'interests-received',
        builder: (context, state) =>
            const _PlaceholderScreen(name: 'Interests Received'),
      ),
      GoRoute(
        path: '/interests/sent',
        name: 'interests-sent',
        builder: (context, state) =>
            const _PlaceholderScreen(name: 'Interests Sent'),
      ),
      GoRoute(
        path: '/interests/accepted',
        name: 'interests-accepted',
        builder: (context, state) =>
            const _PlaceholderScreen(name: 'Accepted Interests'),
      ),

      // ------------------------------------------------------------------
      // Chat nested routes
      // ------------------------------------------------------------------
      // Note: /chat/video/:roomId must come BEFORE /chat/:roomId so that
      // "video" is not consumed as a :roomId parameter.
      GoRoute(
        path: '/chat/video/:roomId',
        name: 'video-call',
        builder: (context, state) {
          final roomId = state.pathParameters['roomId']!;
          return _PlaceholderScreen(
            name: 'Video Call',
            extra: 'Room ID: $roomId',
          );
        },
      ),
      GoRoute(
        path: '/chat/:roomId',
        name: 'chat-room',
        builder: (context, state) {
          final roomId = state.pathParameters['roomId']!;
          return _PlaceholderScreen(
            name: 'Chat Room',
            extra: 'Room ID: $roomId',
          );
        },
      ),

      // ------------------------------------------------------------------
      // Premium routes
      // ------------------------------------------------------------------
      GoRoute(
        path: '/premium',
        name: 'premium',
        builder: (context, state) =>
            const _PlaceholderScreen(name: 'Premium Plans'),
      ),
      GoRoute(
        path: '/premium/payment',
        name: 'premium-payment',
        builder: (context, state) =>
            const _PlaceholderScreen(name: 'Payment'),
      ),

      // ------------------------------------------------------------------
      // Privacy routes
      // ------------------------------------------------------------------
      GoRoute(
        path: '/privacy',
        name: 'privacy',
        builder: (context, state) =>
            const _PlaceholderScreen(name: 'Privacy Settings'),
      ),
      GoRoute(
        path: '/privacy/blocked',
        name: 'privacy-blocked',
        builder: (context, state) =>
            const _PlaceholderScreen(name: 'Blocked Profiles'),
      ),

      // ------------------------------------------------------------------
      // Settings
      // ------------------------------------------------------------------
      GoRoute(
        path: '/settings',
        name: 'settings',
        builder: (context, state) =>
            const _PlaceholderScreen(name: 'Settings'),
      ),

      // ------------------------------------------------------------------
      // Success stories
      // ------------------------------------------------------------------
      GoRoute(
        path: '/success-stories',
        name: 'success-stories',
        builder: (context, state) =>
            const _PlaceholderScreen(name: 'Success Stories'),
      ),
      GoRoute(
        path: '/success-stories/share',
        name: 'success-stories-share',
        builder: (context, state) =>
            const _PlaceholderScreen(name: 'Share Story'),
      ),
    ],
    errorBuilder: (context, state) => _PlaceholderScreen(
      name: 'Page Not Found',
      extra: state.error?.toString(),
    ),
  );
});

// ---------------------------------------------------------------------------
// Listenable adapter so GoRouter refreshes when the Firebase auth stream emits
// ---------------------------------------------------------------------------

class _GoRouterRefreshStream extends ChangeNotifier {
  _GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _subscription = stream.asBroadcastStream().listen((_) {
      notifyListeners();
    });
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

// ---------------------------------------------------------------------------
// Placeholder screen -- used until real screens are implemented
// ---------------------------------------------------------------------------

class _PlaceholderScreen extends StatelessWidget {
  const _PlaceholderScreen({
    required this.name,
    this.extra,
  });

  final String name;
  final String? extra;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(name),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.construction_rounded,
                size: 64,
                color: theme.colorScheme.primary.withAlpha(150),
              ),
              const SizedBox(height: 24),
              Text(
                name,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.primary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'This screen is under construction.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withAlpha(160),
                ),
                textAlign: TextAlign.center,
              ),
              if (extra != null) ...[
                const SizedBox(height: 16),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withAlpha(20),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    extra!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontFamily: 'monospace',
                      color: theme.colorScheme.primary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
