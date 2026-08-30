import '../../core/constants/app_constants.dart';
import '../../core/utils/parse.dart';

/// Remote business configuration. Firestore path: `app_config/general`.
/// Managed by the future Admin Panel; the app falls back to [AppConstants].
class AppConfigModel {
  final double deliveryCharge;
  final double freeDeliveryThreshold;
  final String supportPhone;
  final String supportWhatsApp;
  final String supportEmail;
  final String upiId;
  final String upiPayeeName;
  final bool ordersEnabled;
  final String? announcement;

  const AppConfigModel({
    required this.deliveryCharge,
    required this.freeDeliveryThreshold,
    required this.supportPhone,
    required this.supportWhatsApp,
    required this.supportEmail,
    required this.upiId,
    required this.upiPayeeName,
    this.ordersEnabled = true,
    this.announcement,
  });

  factory AppConfigModel.fallback() => const AppConfigModel(
        deliveryCharge: AppConstants.defaultDeliveryCharge,
        freeDeliveryThreshold: AppConstants.freeDeliveryThreshold,
        supportPhone: AppConstants.supportPhone,
        supportWhatsApp: AppConstants.supportWhatsApp,
        supportEmail: AppConstants.supportEmail,
        upiId: AppConstants.upiId,
        upiPayeeName: AppConstants.upiPayeeName,
      );

  factory AppConfigModel.fromMap(Map<String, dynamic> map) {
    final fb = AppConfigModel.fallback();
    return AppConfigModel(
      deliveryCharge: Parse.decimal(map['deliveryCharge'], fb.deliveryCharge),
      freeDeliveryThreshold:
          Parse.decimal(map['freeDeliveryThreshold'], fb.freeDeliveryThreshold),
      supportPhone: Parse.str(map['supportPhone'], fb.supportPhone),
      supportWhatsApp: Parse.str(map['supportWhatsApp'], fb.supportWhatsApp),
      supportEmail: Parse.str(map['supportEmail'], fb.supportEmail),
      upiId: Parse.str(map['upiId'], fb.upiId),
      upiPayeeName: Parse.str(map['upiPayeeName'], fb.upiPayeeName),
      ordersEnabled: Parse.boolean(map['ordersEnabled'], true),
      announcement: Parse.strOrNull(map['announcement']),
    );
  }

  Map<String, dynamic> toMap() => {
        'deliveryCharge': deliveryCharge,
        'freeDeliveryThreshold': freeDeliveryThreshold,
        'supportPhone': supportPhone,
        'supportWhatsApp': supportWhatsApp,
        'supportEmail': supportEmail,
        'upiId': upiId,
        'upiPayeeName': upiPayeeName,
        'ordersEnabled': ordersEnabled,
        'announcement': announcement,
      };

  double deliveryChargeFor(double subtotal) =>
      subtotal >= freeDeliveryThreshold ? 0 : deliveryCharge;
}
