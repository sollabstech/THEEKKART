import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_loader.dart';
import '../../../data/models/order_model.dart';
import '../controllers/payment_controller.dart';

class PaymentView extends GetView<PaymentController> {
  const PaymentView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceAlt,
      appBar: AppBar(title: const Text('Payment')),
      body: Obx(() => LoadingOverlay(
            isLoading: controller.placing.value,
            message: 'Placing your order…',
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              children: [
                Text('Choose a payment method', style: AppTextStyles.subtitle),
                const SizedBox(height: 12),
                _MethodCard(
                  selected: controller.method.value == PaymentMethod.cod,
                  onTap: () => controller.select(PaymentMethod.cod),
                  icon: Icons.payments_rounded,
                  title: 'Cash on Delivery',
                  subtitle: 'Pay the delivery partner when your order arrives',
                ),
                const SizedBox(height: 12),
                _MethodCard(
                  selected: controller.method.value == PaymentMethod.upi,
                  onTap: () => controller.select(PaymentMethod.upi),
                  icon: Icons.qr_code_2_rounded,
                  title: 'UPI / Manual payment',
                  subtitle: 'Pay to our UPI ID and share the reference',
                  expanded: _upiDetails(),
                ),
                const SizedBox(height: 22),
                _billCard(),
              ],
            ),
          )),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Obx(() => AppButton(
                label: 'Place Order · ${Formatters.money(controller.total)}',
                isLoading: controller.placing.value,
                onPressed: controller.placeOrder,
              )),
        ),
      ),
    );
  }

  Widget _upiDetails() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.surfaceAlt,
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(controller.upiPayeeName,
                        style: AppTextStyles.caption),
                    const SizedBox(height: 2),
                    Text(controller.upiId, style: AppTextStyles.bodyStrong),
                  ],
                ),
              ),
              TextButton.icon(
                onPressed: controller.copyUpiId,
                icon: const Icon(Icons.copy_rounded, size: 16),
                label: const Text('Copy'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: controller.upiRefCtrl,
          style: AppTextStyles.body,
          decoration: const InputDecoration(
            labelText: 'Payment reference / UTR (optional)',
            hintText: 'e.g. 4573xxxx1290',
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            const Icon(Icons.info_outline_rounded,
                size: 14, color: AppColors.inkMuted),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                'Our team verifies manual payments before dispatch.',
                style: AppTextStyles.caption,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _billCard() {
    final d = controller.draft;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          _row('Items (${d.items.length})', Formatters.money(d.subtotal)),
          const SizedBox(height: 6),
          _row(
            'Delivery',
            d.deliveryCharge == 0
                ? 'FREE'
                : Formatters.money(d.deliveryCharge),
          ),
          const Divider(height: 20),
          _row('Total', Formatters.money(d.total), bold: true),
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

class _MethodCard extends StatelessWidget {
  const _MethodCard({
    required this.selected,
    required this.onTap,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.expanded,
  });

  final bool selected;
  final VoidCallback onTap;
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? expanded;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppTheme.radiusLg),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
            width: selected ? 1.6 : 1,
          ),
        ),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: selected
                        ? AppColors.primaryTint
                        : AppColors.surfaceAlt,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon,
                      size: 20,
                      color: selected
                          ? AppColors.primary
                          : AppColors.inkSecondary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: AppTextStyles.bodyStrong),
                      const SizedBox(height: 2),
                      Text(subtitle, style: AppTextStyles.caption),
                    ],
                  ),
                ),
                Icon(
                  selected
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_unchecked_rounded,
                  color: selected ? AppColors.primary : AppColors.inkDisabled,
                ),
              ],
            ),
            if (selected && expanded != null) expanded!,
          ],
        ),
      ),
    );
  }
}
