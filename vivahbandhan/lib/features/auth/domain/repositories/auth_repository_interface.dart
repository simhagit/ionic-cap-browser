import 'package:firebase_auth/firebase_auth.dart';

/// Abstract interface for authentication operations.
///
/// All methods return an [AuthResult] which wraps either a successful [User]
/// or an error message string, avoiding exceptions in the business layer.
abstract class IAuthRepository {
  /// Stream of authentication state changes (logged-in user or `null`).
  Stream<User?> get authStateChanges;

  /// The currently signed-in user, or `null`.
  User? get currentUser;

  /// Initiates phone number verification.
  ///
  /// On success the [onCodeSent] callback is called with the verification ID.
  /// On failure an error message is returned.
  Future<AuthResult<String>> signInWithPhone({
    required String phoneNumber,
    required void Function(String verificationId, int? resendToken) onCodeSent,
    required void Function(PhoneAuthCredential credential)
        onAutoVerificationCompleted,
    int? forceResendingToken,
  });

  /// Verifies the OTP code sent to the phone number.
  Future<AuthResult<User>> verifyOtp({
    required String verificationId,
    required String smsCode,
  });

  /// Signs in with email and password.
  Future<AuthResult<User>> signInWithEmail({
    required String email,
    required String password,
  });

  /// Creates a new account with email and password.
  Future<AuthResult<User>> signUpWithEmail({
    required String email,
    required String password,
  });

  /// Signs in with Google.
  Future<AuthResult<User>> signInWithGoogle();

  /// Sends a password reset email.
  Future<AuthResult<void>> resetPassword({required String email});

  /// Signs out the current user.
  Future<AuthResult<void>> signOut();
}

/// A simple result wrapper that holds either a success value or an error
/// message.  Avoids throwing exceptions for expected auth failures.
class AuthResult<T> {
  final T? _value;
  final String? _error;

  const AuthResult.success(T value)
      : _value = value,
        _error = null;

  const AuthResult.error(String message)
      : _value = null,
        _error = message;

  /// A convenience constructor for void-returning success operations.
  const AuthResult.ok()
      : _value = null,
        _error = null;

  bool get isSuccess => _error == null;
  bool get isError => _error != null;

  T get value {
    if (_error != null) {
      throw StateError('Cannot access value on an error result: $_error');
    }
    return _value as T;
  }

  String get error {
    if (_error == null) {
      throw StateError('Cannot access error on a success result');
    }
    return _error;
  }

  /// Folds this result into a single value.
  R fold<R>({
    required R Function(T value) onSuccess,
    required R Function(String error) onError,
  }) {
    if (_error != null) {
      return onError(_error);
    }
    return onSuccess(_value as T);
  }
}
