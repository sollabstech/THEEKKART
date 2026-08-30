/// Named route identifiers. Use `Get.toNamed(AppRoutes.x)` everywhere –
/// never construct routes as raw strings at call sites.
abstract class AppRoutes {
  static const splash = '/splash';
  static const login = '/login';
  static const otp = '/otp';
  static const profileSetup = '/profile-setup';

  static const main = '/main'; // bottom-nav shell
  static const home = '/home';
  static const categories = '/categories';
  static const search = '/search';
  static const productList = '/product-list';
  static const productDetails = '/product-details';

  static const cart = '/cart';
  static const checkout = '/checkout';
  static const payment = '/payment';

  static const addresses = '/addresses';
  static const addAddress = '/add-address';

  static const orderSuccess = '/order-success';
  static const orders = '/orders';
  static const orderDetails = '/order-details';

  static const askTheekart = '/ask-theekart';
  static const notifications = '/notifications';
  static const profile = '/profile';
  static const support = '/support';
  static const about = '/about';
}
