import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_empty_view.dart';
import '../../../core/widgets/cached_image.dart';
import '../../../core/widgets/quantity_stepper.dart';
import '../../../data/models/cart_model.dart';
import '../../main/controllers/main_controller.dart';
import '../controllers/cart_controller.dart';

class CartView extends GetView<CartController> {
  const CartView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceAlt,
      appBar: AppBar(
        title: Obx(() => Text(controller.isEmpty
            ? 'Your cart'
            : 'Your cart · ${Formatters.itemCount(controller.count)}')),
        actions: [
          Obx(() => controller.isEmpty
              ? const SizedBox.shrink()
              : TextButton(
                  onPressed: _confirmClear,
                  child: const Text('Clear'),
                )),
        ],
      ),
      body: Obx(() {
        if (controller.isEmpty) {
          return AppEmptyView(
            icon: Icons.shopping_cart_outlined,
            title: AppStrings.emptyCartTitle,
            message: AppStrings.emptyCartBody,
            ctaLabel: 'Start shopping',
            onCta: () => MainController.to.goHome(),
          );
        }
        return Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                children: [
                  ...controller.items
                      .map((item) => _CartTile(item: item, controller: controller)
                          .animate()
                          .fadeIn(duration: 250.ms)
                          .slideX(begin: 0.05, end: 0)),
                  const SizedBox(height: 8),
                  if (controller.hasUnavailableItems) _unavailableNote(),
                  _billCard(),
                ],
              ),
            ),
            _checkoutBar(),
          ],
        );
      }),
    );
  }

  Widget _unavailableNote() {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.warningBg,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline_rounded,
              size: 18, color: AppColors.warning),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Some items are currently unavailable and won’t be ordered.',
              style: AppTextStyles.caption,
            ),
          ),
        ],
      ),
    );
  }

  Widget _billCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          _row('Item total', Formatters.money(controller.subtotal)),
          const SizedBox(height: 8),
          Obx(() => _row(
                'Delivery charge',
                controller.deliveryCharge == 0
                    ? 'FREE'
                    : Formatters.money(controller.deliveryCharge),
                valueColor: controller.deliveryCharge == 0
                    ? AppColors.success
                    : null,
              )),
          if (controller.savings > 0) ...[
            const SizedBox(height: 8),
            _row('You save', '- ${Formatters.money(controller.savings)}',
                valueColor: AppColors.success),
          ],
          const Divider(height: 22),
          _row('To pay', Formatters.money(controller.total), bold: true),
          Obx(() {
            final gap = controller.freeDeliveryGap;
            if (gap <= 0) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(
                'Add ${Formatters.money(gap)} more for free delivery',
                style: AppTextStyles.caption.copyWith(color: AppColors.primary),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _row(String label, String value,
      {bool bold = false, Color? valueColor}) {
    final style = bold ? AppTextStyles.bodyStrong : AppTextStyles.bodySmall;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: style),
        Text(value,
            style: (bold ? AppTextStyles.price : AppTextStyles.bodyStrong)
                .copyWith(color: valueColor)),
      ],
    );
  }

  Widget _checkoutBar() {
    return Container(
      padding: EdgeInsets.fromLTRB(
          16, 12, 16, 12 + Get.mediaQuery.padding.bottom),
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: GestureDetector(
        onTap: () => Get.toNamed(AppRoutes.checkout),
        child: Container(
          height: 54,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          decoration: BoxDecoration(
            gradient: AppColors.primaryGradient,
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            boxShadow: AppColors.primaryGlow,
          ),
          child: Row(
            children: [
              Obx(() => Text(
                    Formatters.money(controller.total),
                    style: AppTextStyles.button,
                  )),
              const Spacer(),
              Text('Proceed to Checkout', style: AppTextStyles.button),
              const SizedBox(width: 6),
              const Icon(Icons.arrow_forward_rounded,
                  color: Colors.white, size: 18),
            ],
          ),
        ),
      ),
    );
  }

  void _confirmClear() {
    Get.dialog(
      AlertDialog(
        title: const Text('Clear cart?'),
        content: const Text('This removes all items from your cart.'),
        actions: [
          TextButton(onPressed: Get.back, child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              controller.clear();
              Get.back();
            },
            child: const Text('Clear'),
          ),
        ],
      ),
    );
  }
}

class _CartTile extends StatelessWidget {
  const _CartTile({required this.item, required this.controller});
  final CartItem item;
  final CartController controller;

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey(item.productId),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => controller.remove(item.productId),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: AppColors.errorBg,
          borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        ),
        child: const Icon(Icons.delete_outline_rounded, color: AppColors.error),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppTheme.radiusLg),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            CachedImage(
              url: item.imageUrl,
              width: 64,
              height: 64,
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              fallbackIcon: Icons.shopping_bag_rounded,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodyStrong),
                  const SizedBox(height: 2),
                  Text(item.unit, style: AppTextStyles.caption),
                  const SizedBox(height: 6),
                  if (!item.inStock)
                    Text('Unavailable',
                        style: AppTextStyles.caption
                            .copyWith(color: AppColors.error))
                  else
                    Text(Formatters.money(item.price),
                        style: AppTextStyles.price),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                SizedBox(
                  width: 104,
                  child: QuantityStepper(
                    quantity: item.quantity,
                    dense: true,
                    onIncrement: () => controller.increment(item.productId),
                    onDecrement: () => controller.decrement(item.productId),
                  ),
                ),
                const SizedBox(height: 8),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  child: Text(
                    Formatters.money(item.lineTotal),
                    key: ValueKey(item.lineTotal),
                    style: AppTextStyles.bodyStrong,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
