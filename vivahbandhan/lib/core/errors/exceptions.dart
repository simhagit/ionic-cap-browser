/// Custom exception classes for the VivahBandhan app.
///
/// Exceptions represent unexpected or error conditions at the data layer
/// (repositories, data sources, network calls). They are caught and
/// converted into [Failure] objects before reaching the domain / UI layers.

// =============================================================================
// Base exception
// =============================================================================

/// Base exception for all VivahBandhan custom exceptions.
///
/// Extends [Object] and implements [Exception] for compatibility with
/// try/catch blocks. Includes a [message] for debugging and an optional
/// [code] for programmatic handling.
class AppException implements Exception {
  const AppException({
    this.message = 'An unexpected error occurred',
    this.code,
    this.stackTrace,
  });

  /// A human-readable description of the error.
  final String message;

  /// An optional machine-readable error code.
  final String? code;

  /// The stack trace at the point the exception was created, if available.
  final StackTrace? stackTrace;

  @override
  String toString() => '$runtimeType(message: $message, code: $code)';
}

// =============================================================================
// Network exceptions
// =============================================================================

/// Thrown when the device has no internet connection.
class NetworkException extends AppException {
  const NetworkException({
    super.message = 'No internet connection',
    super.code = 'NETWORK_ERROR',
    super.stackTrace,
  });
}

/// Thrown when a network request exceeds the allowed timeout duration.
class TimeoutException extends AppException {
  const TimeoutException({
    super.message = 'Request timed out',
    super.code = 'TIMEOUT',
    super.stackTrace,
    this.duration,
  });

  /// The timeout duration that was exceeded, if known.
  final Duration? duration;
}

// =============================================================================
// Server exceptions
// =============================================================================

/// Thrown when the server returns an error response (e.g. 5xx, unexpected body).
class ServerException extends AppException {
  const ServerException({
    super.message = 'Server error occurred',
    super.code = 'SERVER_ERROR',
    super.stackTrace,
    this.statusCode,
    this.responseBody,
  });

  /// The HTTP status code returned by the server.
  final int? statusCode;

  /// The raw response body, if available, for debugging.
  final String? responseBody;
}

// =============================================================================
// Authentication exceptions
// =============================================================================

/// Thrown when authentication fails (invalid credentials, token issues, etc.).
class AuthException extends AppException {
  const AuthException({
    super.message = 'Authentication failed',
    super.code = 'AUTH_ERROR',
    super.stackTrace,
  });
}

/// Thrown when the user's session has expired.
class SessionExpiredException extends AppException {
  const SessionExpiredException({
    super.message = 'Session has expired',
    super.code = 'SESSION_EXPIRED',
    super.stackTrace,
  });
}

/// Thrown when the user is not authorized to perform an action.
class UnauthorizedException extends AppException {
  const UnauthorizedException({
    super.message = 'Not authorized',
    super.code = 'UNAUTHORIZED',
    super.stackTrace,
  });
}

/// Thrown when OTP verification fails.
class OtpVerificationException extends AppException {
  const OtpVerificationException({
    super.message = 'OTP verification failed',
    super.code = 'OTP_VERIFICATION_FAILED',
    super.stackTrace,
    this.attemptsRemaining,
  });

  /// Number of OTP attempts remaining before lockout, if applicable.
  final int? attemptsRemaining;
}

// =============================================================================
// Firebase exceptions
// =============================================================================

/// Thrown when a Firestore operation fails.
class FirestoreException extends AppException {
  const FirestoreException({
    super.message = 'Firestore operation failed',
    super.code = 'FIRESTORE_ERROR',
    super.stackTrace,
    this.documentPath,
  });

  /// The Firestore document path involved in the failed operation.
  final String? documentPath;
}

/// Thrown when a Firebase Storage operation fails.
class StorageException extends AppException {
  const StorageException({
    super.message = 'Storage operation failed',
    super.code = 'STORAGE_ERROR',
    super.stackTrace,
    this.storagePath,
  });

  /// The storage path involved in the failed operation.
  final String? storagePath;
}

// =============================================================================
// Local storage exceptions
// =============================================================================

/// Thrown when reading from or writing to local cache (Hive, SharedPreferences)
/// fails.
class CacheException extends AppException {
  const CacheException({
    super.message = 'Cache operation failed',
    super.code = 'CACHE_ERROR',
    super.stackTrace,
    this.key,
  });

  /// The cache key involved in the failed operation.
  final String? key;
}

// =============================================================================
// Validation exceptions
// =============================================================================

/// Thrown when data fails validation at the data layer.
class ValidationException extends AppException {
  const ValidationException({
    super.message = 'Validation failed',
    super.code = 'VALIDATION_ERROR',
    super.stackTrace,
    this.fieldErrors = const {},
  });

  /// A map of field names to their respective validation error messages.
  final Map<String, String> fieldErrors;
}

// =============================================================================
// Profile exceptions
// =============================================================================

/// Thrown when a requested profile does not exist.
class ProfileNotFoundException extends AppException {
  const ProfileNotFoundException({
    super.message = 'Profile not found',
    super.code = 'PROFILE_NOT_FOUND',
    super.stackTrace,
    this.profileId,
  });

  /// The ID of the profile that was not found.
  final String? profileId;
}

// =============================================================================
// Payment exceptions
// =============================================================================

/// Thrown when a payment operation fails.
class PaymentException extends AppException {
  const PaymentException({
    super.message = 'Payment failed',
    super.code = 'PAYMENT_ERROR',
    super.stackTrace,
    this.gatewayErrorCode,
    this.orderId,
  });

  /// The error code returned by the payment gateway (e.g. Razorpay).
  final String? gatewayErrorCode;

  /// The order ID associated with the failed payment.
  final String? orderId;
}

// =============================================================================
// Media exceptions
// =============================================================================

/// Thrown when an image upload or processing operation fails.
class ImageUploadException extends AppException {
  const ImageUploadException({
    super.message = 'Image upload failed',
    super.code = 'IMAGE_UPLOAD_ERROR',
    super.stackTrace,
  });
}

/// Thrown when an image exceeds the allowed file size.
class ImageSizeLimitException extends AppException {
  const ImageSizeLimitException({
    super.message = 'Image size exceeds the allowed limit',
    super.code = 'IMAGE_SIZE_LIMIT',
    super.stackTrace,
    this.actualSizeBytes,
    this.maxSizeBytes,
  });

  /// The actual size of the image in bytes.
  final int? actualSizeBytes;

  /// The maximum allowed size in bytes.
  final int? maxSizeBytes;
}

// =============================================================================
// Rate limiting exceptions
// =============================================================================

/// Thrown when the user has exceeded a rate limit.
class RateLimitException extends AppException {
  const RateLimitException({
    super.message = 'Rate limit exceeded',
    super.code = 'RATE_LIMIT',
    super.stackTrace,
    this.retryAfter,
  });

  /// When the user can retry the action, if known.
  final Duration? retryAfter;
}

// =============================================================================
// Permission exceptions
// =============================================================================

/// Thrown when a required device permission is denied.
class PermissionDeniedException extends AppException {
  const PermissionDeniedException({
    super.message = 'Required permission denied',
    super.code = 'PERMISSION_DENIED',
    super.stackTrace,
    this.permission,
  });

  /// The name of the denied permission.
  final String? permission;
}

// =============================================================================
// Feature / premium exceptions
// =============================================================================

/// Thrown when a premium-only feature is accessed by a free user.
class PremiumRequiredException extends AppException {
  const PremiumRequiredException({
    super.message = 'Premium membership required',
    super.code = 'PREMIUM_REQUIRED',
    super.stackTrace,
    this.featureName,
  });

  /// The name of the feature that requires premium.
  final String? featureName;
}
