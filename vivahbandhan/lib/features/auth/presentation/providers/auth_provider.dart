import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:vivahbandhan/features/auth/data/repositories/auth_repository.dart';
import 'package:vivahbandhan/features/auth/domain/repositories/auth_repository_interface.dart';

// ---------------------------------------------------------------------------
// Repository provider
// ---------------------------------------------------------------------------

final authRepositoryProvider = Provider<IAuthRepository>((ref) {
  return AuthRepository();
});

// ---------------------------------------------------------------------------
// Auth state stream provider -- watches Firebase Auth state changes
// ---------------------------------------------------------------------------

final authStateProvider = StreamProvider<User?>((ref) {
  return FirebaseAuth.instance.authStateChanges();
});

// ---------------------------------------------------------------------------
// Auth controller provider
// ---------------------------------------------------------------------------

final authControllerProvider =
    StateNotifierProvider<AuthController, AuthState>((ref) {
  return AuthController(ref.watch(authRepositoryProvider));
});

// ---------------------------------------------------------------------------
// AuthState -- represents the current authentication UI state
// ---------------------------------------------------------------------------

enum AuthStatus { initial, loading, authenticated, error, otpSent }

class AuthState {
  const AuthState({
    this.status = AuthStatus.initial,
    this.user,
    this.errorMessage,
    this.verificationId,
    this.resendToken,
  });

  final AuthStatus status;
  final User? user;
  final String? errorMessage;
  final String? verificationId;
  final int? resendToken;

  /// Initial state.
  const AuthState.initial() : this();

  /// Loading state (e.g. waiting for Firebase response).
  const AuthState.loading()
      : this(status: AuthStatus.loading);

  /// Authenticated state with the signed-in user.
  AuthState.authenticated(User user)
      : this(status: AuthStatus.authenticated, user: user);

  /// Error state with a human-readable message.
  AuthState.error(String message)
      : this(status: AuthStatus.error, errorMessage: message);

  /// OTP has been sent; holds the verification ID for later verification.
  AuthState.otpSent({
    required String verificationId,
    int? resendToken,
  }) : this(
          status: AuthStatus.otpSent,
          verificationId: verificationId,
          resendToken: resendToken,
        );

  bool get isLoading => status == AuthStatus.loading;
  bool get isAuthenticated => status == AuthStatus.authenticated;
  bool get isError => status == AuthStatus.error;
  bool get isOtpSent => status == AuthStatus.otpSent;

  AuthState copyWith({
    AuthStatus? status,
    User? user,
    String? errorMessage,
    String? verificationId,
    int? resendToken,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      errorMessage: errorMessage ?? this.errorMessage,
      verificationId: verificationId ?? this.verificationId,
      resendToken: resendToken ?? this.resendToken,
    );
  }
}

// ---------------------------------------------------------------------------
// AuthController -- StateNotifier that drives authentication actions
// ---------------------------------------------------------------------------

class AuthController extends StateNotifier<AuthState> {
  AuthController(this._repository) : super(const AuthState.initial());

  final IAuthRepository _repository;

  // -----------------------------------------------------------------------
  // Phone authentication
  // -----------------------------------------------------------------------

  /// Sends an OTP to the provided [phoneNumber].
  ///
  /// The phone number should include the country code (e.g. "+919876543210").
  Future<void> signInWithPhone(String phoneNumber) async {
    state = const AuthState.loading();

    final result = await _repository.signInWithPhone(
      phoneNumber: phoneNumber,
      onCodeSent: (verificationId, resendToken) {
        state = AuthState.otpSent(
          verificationId: verificationId,
          resendToken: resendToken,
        );
      },
      onAutoVerificationCompleted: (credential) async {
        // Auto-verification on Android -- sign in immediately.
        try {
          final userCredential =
              await FirebaseAuth.instance.signInWithCredential(credential);
          final user = userCredential.user;
          if (user != null) {
            state = AuthState.authenticated(user);
          }
        } catch (e) {
          state = AuthState.error(e.toString());
        }
      },
    );

    if (result.isError) {
      state = AuthState.error(result.error);
    }
  }

  // -----------------------------------------------------------------------
  // OTP verification
  // -----------------------------------------------------------------------

  /// Verifies the [smsCode] against the current [verificationId].
  Future<void> verifyOtp(String smsCode) async {
    final verificationId = state.verificationId;
    if (verificationId == null) {
      state = AuthState.error('No verification ID found. Please request OTP again.');
      return;
    }

    state = const AuthState.loading();

    final result = await _repository.verifyOtp(
      verificationId: verificationId,
      smsCode: smsCode,
    );

    result.fold(
      onSuccess: (user) => state = AuthState.authenticated(user),
      onError: (error) => state = AuthState.error(error),
    );
  }

  // -----------------------------------------------------------------------
  // Email authentication
  // -----------------------------------------------------------------------

  /// Signs in with [email] and [password].
  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    state = const AuthState.loading();

    final result = await _repository.signInWithEmail(
      email: email,
      password: password,
    );

    result.fold(
      onSuccess: (user) => state = AuthState.authenticated(user),
      onError: (error) => state = AuthState.error(error),
    );
  }

  /// Registers a new user with [email] and [password].
  Future<void> signUpWithEmail({
    required String email,
    required String password,
  }) async {
    state = const AuthState.loading();

    final result = await _repository.signUpWithEmail(
      email: email,
      password: password,
    );

    result.fold(
      onSuccess: (user) => state = AuthState.authenticated(user),
      onError: (error) => state = AuthState.error(error),
    );
  }

  // -----------------------------------------------------------------------
  // Google Sign-In
  // -----------------------------------------------------------------------

  /// Signs in with Google.
  Future<void> signInWithGoogle() async {
    state = const AuthState.loading();

    final result = await _repository.signInWithGoogle();

    result.fold(
      onSuccess: (user) => state = AuthState.authenticated(user),
      onError: (error) => state = AuthState.error(error),
    );
  }

  // -----------------------------------------------------------------------
  // Password reset
  // -----------------------------------------------------------------------

  /// Sends a password reset email to [email].
  Future<void> resetPassword(String email) async {
    state = const AuthState.loading();

    final result = await _repository.resetPassword(email: email);

    result.fold(
      onSuccess: (_) => state = const AuthState.initial(),
      onError: (error) => state = AuthState.error(error),
    );
  }

  // -----------------------------------------------------------------------
  // Sign out
  // -----------------------------------------------------------------------

  /// Signs out the current user.
  Future<void> signOut() async {
    state = const AuthState.loading();

    final result = await _repository.signOut();

    result.fold(
      onSuccess: (_) => state = const AuthState.initial(),
      onError: (error) => state = AuthState.error(error),
    );
  }

  // -----------------------------------------------------------------------
  // Reset state
  // -----------------------------------------------------------------------

  /// Resets the controller state back to initial.
  void resetState() {
    state = const AuthState.initial();
  }
}
