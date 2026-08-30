import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/models/product_model.dart';
import '../../features/cart/controllers/cart_controller.dart';
import '../routes/app_routes.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import 'cached_image.dart';
import 'quantity_stepper.dart';

/// The product tile used in grids and horizontal rails. Handles its own
/// add-to-cart state (button ⇄ quantity stepper) with a smooth transition.
class ProductCard extends StatelessWidget {
  const ProductCard({
    super.key,
    required this.product,
    this.width,
    this.heroPrefix = 'grid',
  });

  final ProductModel product;
  final double? width;
  final String heroPrefix;

  String get _heroTag => 'product_${heroPrefix}_${product.id}';

  void _open() => Get.toNamed(
        AppRoutes.productDetails,
        arguments: {'product': product, 'heroTag': _heroTag},
      );

  @override
  Widget build(BuildContext context) {
    final cart = Get.find<CartController>();

    return GestureDetector(
      onTap: _open,
      child: Container(
        width: width,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppTheme.radiusLg),
          border: Border.all(color: AppColors.border),
          boxShadow: AppColors.softShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            _imageSection(),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 10, 10, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodyStrong.copyWith(height: 1.25),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    product.unit.isEmpty ? ' ' : product.unit,
                    style: AppTextStyles.caption,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(child: _priceBlock()),
                      _addControl(cart),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _imageSection() {
    return Stack(
      children: [
        Hero(
          tag: _heroTag,
          child: AspectRatio(
            aspectRatio: 1.08,
            child: CachedImage(
              url: product.imageUrl,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(AppTheme.radiusLg),
              ),
              fallbackIcon: Icons.shopping_bag_rounded,
            ),
          ),
        ),
        if (product.hasDiscount && product.inStock)
          Positioned(
            top: 8,
            left: 8,
            child: _badge('${product.discountPercent}% OFF',
                AppColors.primary),
          ),
        if (!product.inStock)
          Positioned.fill(
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(AppTheme.radiusLg)),
              child: ColoredBox(
                color: Colors.white.withValues(alpha: 0.72),
                child: Center(
                  child: _badge('Out of stock', AppColors.inkSecondary),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _badge(String text, Color color) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          text,
          style: AppTextStyles.overline.copyWith(color: Colors.white),
        ),
      );

  Widget _priceBlock() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (product.hasDiscount)
          Text(Formatters.money(product.mrp), style: AppTextStyles.priceStrike),
        Text(Formatters.money(product.price), style: AppTextStyles.price),
      ],
    );
  }

  Widget _addControl(CartController cart) {
    return Obx(() {
      final qty = cart.quantityOf(product.id);
      final disabled = !product.inStock;

      return AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        transitionBuilder: (child, anim) =>
            ScaleTransition(scale: anim, child: child),
        child: qty == 0
            ? _AddButton(
                key: const ValueKey('add'),
                disabled: disabled,
                onTap: disabled ? null : () => cart.add(product),
              )
            : SizedBox(
                key: const ValueKey('stepper'),
                width: 104,
                child: QuantityStepper(
                  quantity: qty,
                  dense: true,
                  onIncrement: () => cart.increment(product.id),
                  onDecrement: () => cart.decrement(product.id),
                ),
              ),
      );
    });
  }
}

class _AddButton extends StatelessWidget {
  const _AddButton({super.key, required this.onTap, required this.disabled});
  final VoidCallback? onTap;
  final bool disabled;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 32,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: disabled ? AppColors.surfaceSunken : AppColors.primaryTint,
          border: Border.all(
            color: disabled ? AppColors.border : AppColors.primary,
            width: 1.3,
          ),
          borderRadius: BorderRadius.circular(AppTheme.radiusSm),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.add_rounded,
                size: 16,
                color: disabled ? AppColors.inkDisabled : AppColors.primary),
            const SizedBox(width: 2),
            Text(
              'ADD',
              style: AppTextStyles.overline.copyWith(
                color: disabled ? AppColors.inkDisabled : AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
