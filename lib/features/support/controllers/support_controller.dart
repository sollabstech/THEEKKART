import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/utils/ui_helpers.dart';
import '../../../data/models/app_config_model.dart';
import '../../../data/repositories/app_config_repository.dart';

class SupportController extends GetxController {
  SupportController(this._config);

  final AppConfigRepository _config;

  AppConfigModel get cfg => _config.value;

  final faqs = const <({String q, String a})>[
    (
      q: 'How long does delivery take?',
      a: 'Most local orders arrive within 30–60 minutes, depending on the shop and your distance.'
    ),
    (
      q: 'How do I pay?',
      a: 'Choose Cash on Delivery, or pay to our UPI ID and share the reference. Card payments are coming soon.'
    ),
    (
      q: 'Can I cancel an order?',
      a: 'Yes — until the shop starts preparing it. Open the order and tap Cancel.'
    ),
    (
      q: 'An item was missing or wrong.',
      a: 'Contact us on WhatsApp with your order number and we’ll make it right.'
    ),
  ];

  Future<void> call() => _launch(Uri(scheme: 'tel', path: cfg.supportPhone));

  Future<void> whatsapp() {
    final number = cfg.supportWhatsApp.replaceAll(RegExp(r'[^\d]'), '');
    return _launch(Uri.parse('https://wa.me/$number'));
  }

  Future<void> email() => _launch(Uri(
        scheme: 'mailto',
        path: cfg.supportEmail,
        query: 'subject=THEEKKART support',
      ));

  Future<void> _launch(Uri uri) async {
    try {
      final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!ok) UiHelpers.error('Nothing on your phone can open this.');
    } catch (_) {
      UiHelpers.error('Could not open that app.');
    }
  }
}
