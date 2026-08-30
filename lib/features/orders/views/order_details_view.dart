import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/view_state.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_error_view.dart';
import '../../../core/widgets/app_loader.dart';
import '../../../core/widgets/cached_image.dart';
import '../../../core/widgets/order_status_widget.dart';
import '../controllers/order_details_controller.dart';

class OrderDetailsView extends GetView<OrderDetailsController> {
  const OrderDetailsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceAlt,
      appBar: AppBar(
        title: Obx(() => Text(controller.order.value?.shortCode ?? 'Order')),
      ),
      body: Obx(() {
        switch (controller.state.value) {
          case ViewState.loading:
            return const AppLoaderView(label: 'Loading order…');
          case ViewState.error:
            return const AppErrorView(
              title: 'Order not found',
              message: 'We couldn’t load this order.',
            );
          case ViewState.ready:
            final order = controller.order.value!;
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              children: [
                _card(
                  child: OrderStatusWidget(
                    status: order.orderStatus,
                    updatedAt: order.updatedAt,
                  ),
                ),
                _card(
                  title: 'Items (${order.itemCount})',
                  child: Column(
                    children: order.items
                        .map((item) => Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Row(
                                children: [
                                  CachedImage(
                                    url: item.imageUrl,
                                    width: 46,
                                    height: 46,
                                    borderRadius: BorderRadius.circular(10),
                                    fallbackIcon: Icons.shopping_bag_rounded,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(item.name,
                                            style: AppTextStyles.bodyStrong,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis),
                                        Text(
                                            '${item.unit}  ·  Qty ${item.quantity}',
                                            style: AppTextStyles.caption),
                                      ],
                                    ),
                                  ),
                                  Text(Formatters.money(item.lineTotal),
                                      style: AppTextStyles.bodyStrong),
                                ],
                              ),
                            ))
                        .toList(),
                  ),
                ),
                _card(
                  title: 'Delivery address',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(order.customerName,
                          style: AppTextStyles.bodyStrong),
                      const SizedBox(height: 4),
                      Text(
                        [
                          order.deliveryAddress,
                          if ((order.landmark ?? '').isNotEmpty)
                            'near ${order.landmark}',
                          order.pincode,
                        ].join(', '),
                        style: AppTextStyles.bodySmall,
                      ),
                      const SizedBox(height: 4),
                      Text(Formatters.phone(order.customerPhone),
                          style: AppTextStyles.caption),
                      if ((order.deliveryInstructions ?? '').isNotEmpty) ...[
                        const Divider(height: 18),
                        Text('“${order.deliveryInstructions}”',
                            style: AppTextStyles.caption),
                      ],
                    ],
                  ),
                ),
                _card(
                  title: 'Payment',
                  child: Column(
                    children: [
                      _row('Method', order.paymentMethod.label),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Status', style: AppTextStyles.bodySmall),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: order.paymentStatus.color
                                  .withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(order.paymentStatus.label,
                                style: AppTextStyles.overline.copyWith(
                                    color: order.paymentStatus.color)),
                          ),
                        ],
                      ),
                      if ((order.paymentReference ?? '').isNotEmpty) ...[
                        const SizedBox(height: 8),
                        _row('Reference', order.paymentReference!),
                      ],
                    ],
                  ),
                ),
                _card(
                  title: 'Bill details',
                  child: Column(
                    children: [
                      _row('Item total', Formatters.money(order.subtotal)),
                      const SizedBox(height: 6),
                      _row(
                        'Delivery charge',
                        order.deliveryCharge == 0
                            ? 'FREE'
                            : Formatters.money(order.deliveryCharge),
                      ),
                      const Divider(height: 18),
                      _row('Total paid', Formatters.money(order.totalAmount),
                          bold: true),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Obx(() => AppButton(
                            label: 'Reorder',
                            icon: Icons.refresh_rounded,
                            variant: AppButtonVariant.secondary,
                            isLoading: controller.reordering.value,
                            onPressed: controller.reorder,
                          )),
                    ),
                    if (controller.canCancel) ...[
                      const SizedBox(width: 12),
                      Expanded(
                        child: Obx(() => AppButton(
                              label: 'Cancel',
                              variant: AppButtonVariant.ghost,
                              isLoading: controller.cancelling.value,
                              onPressed: controller.cancelOrder,
                            )),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 12),
                Center(
                  child: Text(
                    'Placed on ${Formatters.dateTime(order.createdAt)}',
                    style: AppTextStyles.caption,
                  ),
                ),
              ],
            );
        }
      }),
    );
  }

  Widget _card({String? title, required Widget child}) {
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
          if (title != null) ...[
            Text(title, style: AppTextStyles.subtitle),
            const SizedBox(height: 12),
          ],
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
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: bold ? AppTextStyles.price : AppTextStyles.bodyStrong,
          ),
        ),
      ],
    );
  }
}
