import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_button.dart';
import '../controllers/order_success_controller.dart';

class OrderSuccessView extends GetView<OrderSuccessController> {
  const OrderSuccessView({super.key});

  @override
  Widget build(BuildContext context) {
    final order = controller.order;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) controller.continueShopping();
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const Spacer(),
                const _SuccessCheck(),
                const SizedBox(height: 26),
                Text('Order placed! 🎉', style: AppTextStyles.h1)
                    .animate()
                    .fadeIn(delay: 300.ms)
                    .moveY(begin: 10, end: 0),
                const SizedBox(height: 6),
                Text(
                  'Thanks ${order.customerName.split(' ').first}, we’re on it.',
                  style: AppTextStyles.bodySmall,
                  textAlign: TextAlign.center,
                ).animate().fadeIn(delay: 400.ms),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceAlt,
                    borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                  ),
                  child: Column(
                    children: [
                      _row('Order number', order.shortCode),
                      const Divider(height: 20),
                      _row('Total', Formatters.money(order.totalAmount)),
                      const Divider(height: 20),
                      _row('Payment', order.paymentMethod.shortLabel),
                      const Divider(height: 20),
                      _row('Status', controller.eta),
                    ],
                  ),
                ).animate().fadeIn(delay: 500.ms).moveY(begin: 16, end: 0),
                const Spacer(),
                AppButton(
                  label: 'Track Order',
                  icon: Icons.local_shipping_outlined,
                  onPressed: controller.trackOrder,
                ).animate().fadeIn(delay: 650.ms),
                const SizedBox(height: 10),
                AppButton(
                  label: 'Continue Shopping',
                  variant: AppButtonVariant.secondary,
                  onPressed: controller.continueShopping,
                ).animate().fadeIn(delay: 720.ms),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _row(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTextStyles.bodySmall),
        Text(value, style: AppTextStyles.bodyStrong),
      ],
    );
  }
}

class _SuccessCheck extends StatelessWidget {
  const _SuccessCheck();

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: 140,
          height: 140,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.success.withValues(alpha: 0.10),
          ),
        )
            .animate()
            .scale(duration: 500.ms, curve: Curves.easeOutBack)
            .then()
            .shimmer(duration: 900.ms, color: AppColors.success.withValues(alpha: 0.2)),
        Container(
          width: 96,
          height: 96,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: [Color(0xFF3CCB7F), AppColors.success],
            ),
          ),
          child: const Icon(Icons.check_rounded, color: Colors.white, size: 52),
        )
            .animate()
            .scale(
              delay: 150.ms,
              duration: 450.ms,
              curve: Curves.easeOutBack,
              begin: const Offset(0.3, 0.3),
              end: const Offset(1, 1),
            )
            .fadeIn(),
      ],
    );
  }
}
