import 'package:flutter/material.dart';

import '../../data/models/order_model.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import 'cached_image.dart';

/// Compact order row for the history list.
class OrderCard extends StatelessWidget {
  const OrderCard({super.key, required this.order, required this.onTap});

  final OrderModel order;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppTheme.radiusLg),
          border: Border.all(color: AppColors.border),
          boxShadow: AppColors.softShadow,
        ),
        child: Column(
          children: [
            Row(
              children: [
                Text(order.shortCode, style: AppTextStyles.bodyStrong),
                const Spacer(),
                _statusPill(order.orderStatus),
              ],
            ),
            const SizedBox(height: 4),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                Formatters.friendlyDate(order.createdAt),
                style: AppTextStyles.caption,
              ),
            ),
            const Divider(height: 18),
            Row(
              children: [
                _thumbs(),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '${Formatters.itemCount(order.itemCount)} · ${order.items.map((e) => e.name).take(2).join(', ')}${order.items.length > 2 ? '…' : ''}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.caption,
                  ),
                ),
                const SizedBox(width: 8),
                Text(Formatters.money(order.totalAmount),
                    style: AppTextStyles.price),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _thumbs() {
    final items = order.items.take(3).toList();
    return SizedBox(
      width: 40 + (items.length - 1) * 16.0,
      height: 40,
      child: Stack(
        children: [
          for (var i = 0; i < items.length; i++)
            Positioned(
              left: i * 16.0,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.white, width: 1.5),
                ),
                child: CachedImage(
                  url: items[i].imageUrl,
                  width: 40,
                  height: 40,
                  borderRadius: BorderRadius.circular(7),
                  fallbackIcon: Icons.shopping_bag_rounded,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _statusPill(OrderStatus status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: status.color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(status.icon, size: 12, color: status.color),
          const SizedBox(width: 4),
          Text(status.label,
              style: AppTextStyles.overline.copyWith(color: status.color)),
        ],
      ),
    );
  }
}
