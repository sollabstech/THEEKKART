/// User-facing copy. Kept in one place so tone stays consistent and a
/// localisation layer can be added later without hunting through widgets.
class AppStrings {
  AppStrings._();

  // Auth
  static const String welcomeTitle = 'Welcome to THEEKKART';
  static const String welcomeSubtitle =
      'Everything you need, delivered locally.';
  static const String continueWithGoogle = 'Continue with Google';
  static const String enterMobile = 'Enter your mobile number';
  static const String otpTitle = 'Verify your number';
  static String otpSubtitle(String phone) =>
      'We sent a 6-digit code to $phone';

  // Empty states
  static const String emptyCartTitle = 'Your cart is empty';
  static const String emptyCartBody =
      'Start shopping and discover local favourites.';
  static const String emptyOrdersTitle = 'No orders yet';
  static const String emptyOrdersBody =
      'Your past orders will show up here.';
  static const String emptyNotifsTitle = 'You’re all caught up';
  static const String emptyNotifsBody =
      'Order updates and offers will appear here.';
  static const String emptyAddressTitle = 'No saved addresses';
  static const String emptyAddressBody =
      'Add an address so we know where to deliver.';
  static const String noSearchResults = 'Sorry, we couldn’t find that.';
  static const String noSearchResultsCta = 'Ask THEEKKART';

  // Errors
  static const String genericErrorTitle = 'Something went wrong.';
  static const String genericErrorBody = 'Please try again.';
  static const String noInternetTitle = 'No internet connection';
  static const String noInternetBody =
      'Check your connection and try again.';
  static const String retry = 'Retry';

  // Order status friendly lines
  static const Map<String, String> orderStatusLine = {
    'received': 'We’ve received your order 📝',
    'confirmed': 'Your order is confirmed ✅',
    'preparing': 'Your order is being prepared 🍳',
    'out_for_delivery': 'Out for delivery 🚴',
    'delivered': 'Delivered 🎉',
    'cancelled': 'This order was cancelled',
  };
}
