/// Centralized asset path constants for the VivahBandhan app.
///
/// All paths are relative to the project root and match the asset declarations
/// in `pubspec.yaml`.
class AssetPaths {
  AssetPaths._();

  // ──────────────────────────────────────────────────────────────────────────
  // Base Directories
  // ──────────────────────────────────────────────────────────────────────────

  static const String _imagesBase = 'assets/images';
  static const String _fontsBase = 'assets/fonts';

  // ──────────────────────────────────────────────────────────────────────────
  // App Branding
  // ──────────────────────────────────────────────────────────────────────────

  static const String appLogo = '$_imagesBase/app_logo.png';
  static const String appLogoLight = '$_imagesBase/app_logo_light.png';
  static const String appLogoDark = '$_imagesBase/app_logo_dark.png';
  static const String appIcon = '$_imagesBase/app_icon.png';
  static const String splashBackground = '$_imagesBase/splash_background.png';

  // ──────────────────────────────────────────────────────────────────────────
  // Onboarding
  // ──────────────────────────────────────────────────────────────────────────

  static const String onboarding1 = '$_imagesBase/onboarding_1.png';
  static const String onboarding2 = '$_imagesBase/onboarding_2.png';
  static const String onboarding3 = '$_imagesBase/onboarding_3.png';

  // ──────────────────────────────────────────────────────────────────────────
  // Placeholders & Defaults
  // ──────────────────────────────────────────────────────────────────────────

  static const String defaultMaleAvatar = '$_imagesBase/default_male_avatar.png';
  static const String defaultFemaleAvatar = '$_imagesBase/default_female_avatar.png';
  static const String photoPlaceholder = '$_imagesBase/photo_placeholder.png';
  static const String noImageAvailable = '$_imagesBase/no_image_available.png';

  // ──────────────────────────────────────────────────────────────────────────
  // Illustrations / Empty States
  // ──────────────────────────────────────────────────────────────────────────

  static const String emptyMatches = '$_imagesBase/empty_matches.png';
  static const String emptyChat = '$_imagesBase/empty_chat.png';
  static const String emptyNotifications = '$_imagesBase/empty_notifications.png';
  static const String emptySearch = '$_imagesBase/empty_search.png';
  static const String emptyShortlist = '$_imagesBase/empty_shortlist.png';
  static const String noInternet = '$_imagesBase/no_internet.png';
  static const String serverError = '$_imagesBase/server_error.png';
  static const String successIllustration = '$_imagesBase/success_illustration.png';

  // ──────────────────────────────────────────────────────────────────────────
  // Authentication
  // ──────────────────────────────────────────────────────────────────────────

  static const String loginBackground = '$_imagesBase/login_background.png';
  static const String otpVerification = '$_imagesBase/otp_verification.png';
  static const String googleIcon = '$_imagesBase/google_icon.png';
  static const String phoneIcon = '$_imagesBase/phone_icon.png';

  // ──────────────────────────────────────────────────────────────────────────
  // Profile
  // ──────────────────────────────────────────────────────────────────────────

  static const String profileVerifiedBadge = '$_imagesBase/verified_badge.png';
  static const String profilePremiumBadge = '$_imagesBase/premium_badge.png';
  static const String profileCoverDefault = '$_imagesBase/profile_cover_default.png';

  // ──────────────────────────────────────────────────────────────────────────
  // Subscription / Payment
  // ──────────────────────────────────────────────────────────────────────────

  static const String premiumCrown = '$_imagesBase/premium_crown.png';
  static const String premiumBanner = '$_imagesBase/premium_banner.png';
  static const String paymentSuccess = '$_imagesBase/payment_success.png';
  static const String paymentFailed = '$_imagesBase/payment_failed.png';

  // ──────────────────────────────────────────────────────────────────────────
  // Matching / Interests
  // ──────────────────────────────────────────────────────────────────────────

  static const String heartIcon = '$_imagesBase/heart_icon.png';
  static const String matchFound = '$_imagesBase/match_found.png';
  static const String interestSent = '$_imagesBase/interest_sent.png';
  static const String interestAccepted = '$_imagesBase/interest_accepted.png';
  static const String interestDeclined = '$_imagesBase/interest_declined.png';

  // ──────────────────────────────────────────────────────────────────────────
  // Icons / Miscellaneous
  // ──────────────────────────────────────────────────────────────────────────

  static const String filterIcon = '$_imagesBase/filter_icon.png';
  static const String settingsIcon = '$_imagesBase/settings_icon.png';
  static const String shareIcon = '$_imagesBase/share_icon.png';
  static const String reportIcon = '$_imagesBase/report_icon.png';
  static const String blockIcon = '$_imagesBase/block_icon.png';
  static const String videoCameraIcon = '$_imagesBase/video_camera_icon.png';
  static const String chatBubbleIcon = '$_imagesBase/chat_bubble_icon.png';

  // ──────────────────────────────────────────────────────────────────────────
  // Fonts
  // ──────────────────────────────────────────────────────────────────────────

  static const String poppinsRegular = '$_fontsBase/Poppins-Regular.ttf';
  static const String poppinsMedium = '$_fontsBase/Poppins-Medium.ttf';
  static const String poppinsSemiBold = '$_fontsBase/Poppins-SemiBold.ttf';
  static const String poppinsBold = '$_fontsBase/Poppins-Bold.ttf';
}
