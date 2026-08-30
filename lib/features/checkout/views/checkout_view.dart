import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/cached_image.dart';
import '../controllers/checkout_controller.dart';

class CheckoutView extends GetView<CheckoutController> {
  const CheckoutView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceAlt,
      appBar: AppBar(title: const Text('Checkout')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          _sectionCard(
            title: 'Delivery address',
            trailing: TextButton(
              onPressed: controller.changeAddress,
              child: const Text('Change'),
            ),
            child: Obx(() {
              if (controller.loadingAddress.value) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              final a = controller.address.value;
              if (a == null) {
                return _addAddressPrompt();
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.location_on_rounded,
                          size: 16, color: AppColors.primary),
                      const SizedBox(width: 6),
                      Text(a.label.display, style: AppTextStyles.bodyStrong),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(a.oneLine, style: AppTextStyles.bodySmall),
                ],
              );
            }),
          ),
          _sectionCard(
            title: 'Contact',
            child: Row(
              children: [
                const Icon(Icons.phone_rounded,
                    size: 16, color: AppColors.inkMuted),
                const SizedBox(width: 8),
                Text(
                  Formatters.phone(controller.phone),
                  style: AppTextStyles.body,
                ),
              ],
            ),
          ),
          _sectionCard(
            title: 'Delivery instructions (optional)',
            child: TextField(
              controller: controller.instructionsCtrl,
              maxLines: 3,
              minLines: 2,
              style: AppTextStyles.body,
              decoration: const InputDecoration(
                hintText: 'e.g. Call on arrival, leave at the gate…',
              ),
            ),
          ),
          _sectionCard(
            title: 'Order summary',
            child: Column(
              children: [
                ...controller.cart.items.map((item) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        children: [
                          CachedImage(
                            url: item.imageUrl,
                            width: 40,
                            height: 40,
                            borderRadius: BorderRadius.circular(8),
                            fallbackIcon: Icons.shopping_bag_rounded,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              '${item.name}  ×${item.quantity}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: item.inStock
                                  ? AppTextStyles.bodySmall
                                  : AppTextStyles.bodySmall.copyWith(
                                      color: AppColors.error,
                                      decoration: TextDecoration.lineThrough,
                                    ),
                            ),
                          ),
                          Text(Formatters.money(item.lineTotal),
                              style: AppTextStyles.bodyStrong),
                        ],
                      ),
                    )),
                const Divider(height: 20),
                _row('Subtotal', Formatters.money(controller.subtotal)),
                const SizedBox(height: 6),
                _row(
                  'Delivery',
                  controller.deliveryCharge == 0
                      ? 'FREE'
                      : Formatters.money(controller.deliveryCharge),
                ),
                const Divider(height: 20),
                _row('Total', Formatters.money(controller.total), bold: true),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: AppButton(
            label: 'Continue to Payment',
            icon: Icons.lock_outline_rounded,
            onPressed: controller.continueToPayment,
          ),
        ),
      ),
    );
  }

  Widget _addAddressPrompt() {
    return Column(
      children: [
        Text('No delivery address selected', style: AppTextStyles.bodySmall),
        const SizedBox(height: 10),
        AppButton(
          label: 'Add delivery address',
          variant: AppButtonVariant.secondary,
          expand: false,
          onPressed: controller.changeAddress,
        ),
      ],
    );
  }

  Widget _sectionCard({
    required String title,
    required Widget child,
    Widget? trailing,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(title, style: AppTextStyles.subtitle)),
              ?trailing,
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }

  Widget _row(String label, String value, {bool bold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: bold ? AppTextStyles.bodyStrong : AppTextStyles.bodySmall),
        Text(value,
            style: bold ? AppTextStyles.price : AppTextStyles.bodyStrong),
      ],
    );
  }
}
