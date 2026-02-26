import 'package:equatable/equatable.dart';

/// Base failure class for the VivahBandhan app.
///
/// All domain-level failures extend this class. Failures are used to
/// represent error states that have been anticipated and handled gracefully
/// (as opposed to unexpected [Exception]s).
///
/// Uses [Equatable] so that failures can be compared by value in tests and
/// state management.
abstract class Failure extends Equatable {
  const Failure({this.message = 'An unexpected error occurred', this.code});

  /// A human-readable description of what went wrong.
  final String message;

  /// An optional machine-readable error code for logging / analytics.
  final String? code;

  @override
  List<Object?> get props => [message, code];

  @override
  String toString() => '$runtimeType(message: $message, code: $code)';
}

// =============================================================================
// Network failures
// =============================================================================

/// The device has no internet connection.
class NetworkFailure extends Failure {
  const NetworkFailure({
    super.message = 'No internet connection. Please check your network settings.',
    super.code = 'NETWORK_ERROR',
  });
}

/// A request to the server timed out.
class TimeoutFailure extends Failure {
  const TimeoutFailure({
    super.message = 'The request timed out. Please try again.',
    super.code = 'TIMEOUT',
  });
}

// =============================================================================
// Server / API failures
// =============================================================================

/// A generic server-side error (5xx or unexpected response).
class ServerFailure extends Failure {
  const ServerFailure({
    super.message = 'Something went wrong on our end. Please try again later.',
    super.code = 'SERVER_ERROR',
    this.statusCode,
  });

  /// The HTTP status code returned by the server, if available.
  final int? statusCode;

  @override
  List<Object?> get props => [message, code, statusCode];
}

// =============================================================================
// Authentication failures
// =============================================================================

/// The user's authentication credentials are invalid or expired.
class AuthFailure extends Failure {
  const AuthFailure({
    super.message = 'Authentication failed. Please sign in again.',
    super.code = 'AUTH_ERROR',
  });
}

/// The user attempted an action they are not authorized to perform.
class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure({
    super.message = 'You do not have permission to perform this action.',
    super.code = 'UNAUTHORIZED',
  });
}

/// The user's session has expired and they need to re-authenticate.
class SessionExpiredFailure extends Failure {
  const SessionExpiredFailure({
    super.message = 'Your session has expired. Please sign in again.',
    super.code = 'SESSION_EXPIRED',
  });
}

/// OTP verification failed.
class OtpVerificationFailure extends Failure {
  const OtpVerificationFailure({
    super.message = 'Invalid OTP. Please check and try again.',
    super.code = 'OTP_VERIFICATION_FAILED',
  });
}

// =============================================================================
// Firebase / Firestore failures
// =============================================================================

/// A Firestore-specific operation failed.
class FirestoreFailure extends Failure {
  const FirestoreFailure({
    super.message = 'Database operation failed. Please try again.',
    super.code = 'FIRESTORE_ERROR',
  });
}

/// A Firebase Storage operation failed.
class StorageFailure extends Failure {
  const StorageFailure({
    super.message = 'File storage operation failed. Please try again.',
    super.code = 'STORAGE_ERROR',
  });
}

// =============================================================================
// Local storage / cache failures
// =============================================================================

/// Reading from or writing to local storage failed.
class CacheFailure extends Failure {
  const CacheFailure({
    super.message = 'Failed to access local storage.',
    super.code = 'CACHE_ERROR',
  });
}

// =============================================================================
// Validation failures
// =============================================================================

/// One or more fields failed validation.
class ValidationFailure extends Failure {
  const ValidationFailure({
    super.message = 'Please check the entered details.',
    super.code = 'VALIDATION_ERROR',
    this.fieldErrors = const {},
  });

  /// A map of field names to their respective validation error messages.
  final Map<String, String> fieldErrors;

  @override
  List<Object?> get props => [message, code, fieldErrors];
}

// =============================================================================
// Profile failures
// =============================================================================

/// The requested profile was not found.
class ProfileNotFoundFailure extends Failure {
  const ProfileNotFoundFailure({
    super.message = 'Profile not found.',
    super.code = 'PROFILE_NOT_FOUND',
  });
}

/// Profile update failed.
class ProfileUpdateFailure extends Failure {
  const ProfileUpdateFailure({
    super.message = 'Failed to update profile. Please try again.',
    super.code = 'PROFILE_UPDATE_FAILED',
  });
}

// =============================================================================
// Payment failures
// =============================================================================

/// A payment operation (Razorpay or other gateway) failed.
class PaymentFailure extends Failure {
  const PaymentFailure({
    super.message = 'Payment failed. Please try again or use a different method.',
    super.code = 'PAYMENT_ERROR',
    this.gatewayErrorCode,
  });

  /// The error code returned by the payment gateway (e.g. Razorpay).
  final String? gatewayErrorCode;

  @override
  List<Object?> get props => [message, code, gatewayErrorCode];
}

// =============================================================================
// Media / image failures
// =============================================================================

/// An image upload or processing operation failed.
class ImageUploadFailure extends Failure {
  const ImageUploadFailure({
    super.message = 'Failed to upload image. Please try again.',
    super.code = 'IMAGE_UPLOAD_ERROR',
  });
}

/// Image exceeds the allowed file size.
class ImageSizeLimitFailure extends Failure {
  const ImageSizeLimitFailure({
    super.message = 'Image size exceeds the allowed limit.',
    super.code = 'IMAGE_SIZE_LIMIT',
    this.maxSizeMB = 5,
  });

  /// The maximum allowed image size in megabytes.
  final int maxSizeMB;

  @override
  List<Object?> get props => [message, code, maxSizeMB];
}

// =============================================================================
// Feature-specific failures
// =============================================================================

/// The user has exceeded a rate limit (e.g. interest requests per day).
class RateLimitFailure extends Failure {
  const RateLimitFailure({
    super.message = 'You have reached the daily limit. Please try again tomorrow.',
    super.code = 'RATE_LIMIT',
  });
}

/// A feature requires a premium subscription.
class PremiumRequiredFailure extends Failure {
  const PremiumRequiredFailure({
    super.message = 'This feature is available for premium members only.',
    super.code = 'PREMIUM_REQUIRED',
  });
}

/// Video call connection or Agora-related failure.
class VideoCallFailure extends Failure {
  const VideoCallFailure({
    super.message = 'Video call failed. Please check your connection and try again.',
    super.code = 'VIDEO_CALL_ERROR',
  });
}

// =============================================================================
// Permission failures
// =============================================================================

/// A required device permission (camera, microphone, location, etc.) was denied.
class PermissionDeniedFailure extends Failure {
  const PermissionDeniedFailure({
    super.message = 'Required permission was denied. Please enable it in Settings.',
    super.code = 'PERMISSION_DENIED',
    this.permission,
  });

  /// The name of the denied permission (e.g. "camera", "location").
  final String? permission;

  @override
  List<Object?> get props => [message, code, permission];
}

// =============================================================================
// Generic / unknown failure
// =============================================================================

/// A catch-all for truly unexpected errors that don't fit other categories.
class UnknownFailure extends Failure {
  const UnknownFailure({
    super.message = 'An unexpected error occurred. Please try again.',
    super.code = 'UNKNOWN_ERROR',
  });
}
