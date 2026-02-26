import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'package:vivahbandhan/features/auth/domain/repositories/auth_repository_interface.dart';

/// Concrete implementation of [IAuthRepository] backed by Firebase Auth and
/// Google Sign-In.
class AuthRepository implements IAuthRepository {
  AuthRepository({
    FirebaseAuth? firebaseAuth,
    GoogleSignIn? googleSignIn,
  })  : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance,
        _googleSignIn = googleSignIn ?? GoogleSignIn();

  final FirebaseAuth _firebaseAuth;
  final GoogleSignIn _googleSignIn;

  // ---------------------------------------------------------------------------
  // Streams / getters
  // ---------------------------------------------------------------------------

  @override
  Stream<User?> get authStateChanges => _firebaseAuth.authStateChanges();

  @override
  User? get currentUser => _firebaseAuth.currentUser;

  // ---------------------------------------------------------------------------
  // Phone authentication
  // ---------------------------------------------------------------------------

  @override
  Future<AuthResult<String>> signInWithPhone({
    required String phoneNumber,
    required void Function(String verificationId, int? resendToken) onCodeSent,
    required void Function(PhoneAuthCredential credential)
        onAutoVerificationCompleted,
    int? forceResendingToken,
  }) async {
    try {
      final completer = Completer<AuthResult<String>>();

      await _firebaseAuth.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        forceResendingToken: forceResendingToken,
        verificationCompleted: (PhoneAuthCredential credential) {
          onAutoVerificationCompleted(credential);
        },
        verificationFailed: (FirebaseAuthException e) {
          if (!completer.isCompleted) {
            completer.complete(
              AuthResult.error(_mapFirebaseError(e)),
            );
          }
        },
        codeSent: (String verificationId, int? resendToken) {
          onCodeSent(verificationId, resendToken);
          if (!completer.isCompleted) {
            completer.complete(AuthResult.success(verificationId));
          }
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          // Timeout is informational; we already handled codeSent above.
        },
        timeout: const Duration(seconds: 60),
      );

      return completer.future;
    } on FirebaseAuthException catch (e) {
      return AuthResult.error(_mapFirebaseError(e));
    } catch (e) {
      return AuthResult.error(e.toString());
    }
  }

  @override
  Future<AuthResult<User>> verifyOtp({
    required String verificationId,
    required String smsCode,
  }) async {
    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: smsCode,
      );
      final userCredential =
          await _firebaseAuth.signInWithCredential(credential);
      final user = userCredential.user;
      if (user == null) {
        return const AuthResult.error('Verification failed. Please try again.');
      }
      return AuthResult.success(user);
    } on FirebaseAuthException catch (e) {
      return AuthResult.error(_mapFirebaseError(e));
    } catch (e) {
      return AuthResult.error(e.toString());
    }
  }

  // ---------------------------------------------------------------------------
  // Email authentication
  // ---------------------------------------------------------------------------

  @override
  Future<AuthResult<User>> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final userCredential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = userCredential.user;
      if (user == null) {
        return const AuthResult.error('Sign-in failed. Please try again.');
      }
      return AuthResult.success(user);
    } on FirebaseAuthException catch (e) {
      return AuthResult.error(_mapFirebaseError(e));
    } catch (e) {
      return AuthResult.error(e.toString());
    }
  }

  @override
  Future<AuthResult<User>> signUpWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final userCredential =
          await _firebaseAuth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = userCredential.user;
      if (user == null) {
        return const AuthResult.error('Registration failed. Please try again.');
      }
      return AuthResult.success(user);
    } on FirebaseAuthException catch (e) {
      return AuthResult.error(_mapFirebaseError(e));
    } catch (e) {
      return AuthResult.error(e.toString());
    }
  }

  // ---------------------------------------------------------------------------
  // Google Sign-In
  // ---------------------------------------------------------------------------

  @override
  Future<AuthResult<User>> signInWithGoogle() async {
    try {
      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        return const AuthResult.error('Google sign-in was cancelled.');
      }

      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential =
          await _firebaseAuth.signInWithCredential(credential);
      final user = userCredential.user;
      if (user == null) {
        return const AuthResult.error(
          'Google sign-in failed. Please try again.',
        );
      }
      return AuthResult.success(user);
    } on FirebaseAuthException catch (e) {
      return AuthResult.error(_mapFirebaseError(e));
    } catch (e) {
      return AuthResult.error(e.toString());
    }
  }

  // ---------------------------------------------------------------------------
  // Password reset
  // ---------------------------------------------------------------------------

  @override
  Future<AuthResult<void>> resetPassword({required String email}) async {
    try {
      await _firebaseAuth.sendPasswordResetEmail(email: email.trim());
      return const AuthResult.ok();
    } on FirebaseAuthException catch (e) {
      return AuthResult.error(_mapFirebaseError(e));
    } catch (e) {
      return AuthResult.error(e.toString());
    }
  }

  // ---------------------------------------------------------------------------
  // Sign out
  // ---------------------------------------------------------------------------

  @override
  Future<AuthResult<void>> signOut() async {
    try {
      await Future.wait([
        _firebaseAuth.signOut(),
        _googleSignIn.signOut(),
      ]);
      return const AuthResult.ok();
    } catch (e) {
      return AuthResult.error(e.toString());
    }
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  /// Maps common [FirebaseAuthException] codes to user-friendly messages.
  String _mapFirebaseError(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-phone-number':
        return 'The phone number is not valid.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'session-expired':
        return 'The OTP has expired. Please request a new one.';
      case 'invalid-verification-code':
        return 'Invalid OTP. Please check and try again.';
      case 'user-not-found':
        return 'No account found with this email.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'email-already-in-use':
        return 'An account already exists with this email.';
      case 'weak-password':
        return 'The password is too weak. Use at least 8 characters.';
      case 'invalid-email':
        return 'The email address is not valid.';
      case 'user-disabled':
        return 'This account has been disabled. Contact support.';
      case 'operation-not-allowed':
        return 'This sign-in method is not enabled.';
      case 'account-exists-with-different-credential':
        return 'An account already exists with a different sign-in method.';
      case 'network-request-failed':
        return 'Network error. Please check your connection.';
      default:
        return e.message ?? 'An unexpected error occurred. Please try again.';
    }
  }
}
