/// App-wide configuration values.
///
/// Anything the future Admin Panel will eventually control lives in the
/// `app_config` Firestore document and is read via `AppConfigRepository`.
/// The values here are build-time fallbacks / dev switches only.
class AppConstants {
  AppConstants._();

  static const String appName = 'THEEKKART';
  static const String tagline = 'In a Kshan, at your doorstep';

  /// Master switch for the data layer.
  ///
  /// `true`  -> repositories serve bundled sample data (no Firebase needed).
  /// `false` -> repositories talk to live Firebase.
  ///
  /// Flip to `false` after `flutterfire configure` + adding `google-services.json`.
  static const bool useMockBackend = true;

  // ---- Fallback business config (overridden by app_config doc) ----
  static const double defaultDeliveryCharge = 25.0;
  static const double freeDeliveryThreshold = 299.0;
  static const String supportPhone = '+919000000000';
  static const String supportWhatsApp = '+919000000000';
  static const String supportEmail = 'support@theekkart.in';
  static const String upiId = 'theekkart@upi';
  static const String upiPayeeName = 'THEEKKART';

  // ---- Auth ----
  static const String defaultCountryCode = '+91';
  static const int otpLength = 6;
  static const int otpResendSeconds = 30;
  static const String mockOtpCode = '123456'; // accepted only in mock mode

  // ---- Misc ----
  static const int searchDebounceMs = 350;
  static const int productPageSize = 20;
  static const Duration pageTransition = Duration(milliseconds: 300);

  // ---- Firestore collections (shared contract with Admin Panel) ----
  static const String cUsers = 'users';
  static const String cAddresses = 'addresses'; // sub-collection of users
  static const String cCategories = 'categories';
  static const String cProducts = 'products';
  static const String cBanners = 'banners';
  static const String cOffers = 'offers';
  static const String cOrders = 'orders';
  static const String cItemRequests = 'item_requests';
  static const String cNotifications = 'notifications';
  static const String cAppConfig = 'app_config';
}
