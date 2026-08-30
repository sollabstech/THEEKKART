import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_error_view.dart';
import '../../../core/widgets/app_loader.dart';
import '../../../core/widgets/cached_image.dart';
import '../../../core/widgets/product_card.dart';
import '../../../core/widgets/quantity_stepper.dart';
import '../../../core/widgets/section_header.dart';
import '../../../data/models/product_model.dart';
import '../../home/controllers/home_controller.dart';
import '../controllers/product_details_controller.dart';

class ProductDetailsView extends GetView<ProductDetailsController> {
  const ProductDetailsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Obx(() {
        switch (controller.state.value) {
          case ViewState.loading:
            return const AppLoaderView(label: 'Loading product…');
          case ViewState.error:
            return Scaffold(
              appBar: AppBar(),
              body: const AppErrorView(
                title: 'Product unavailable',
                message: 'This product may have been removed.',
              ),
            );
          case ViewState.ready:
            final p = controller.product.value!;
            return Stack(
              children: [
                CustomScrollView(
                  slivers: [
                    _imageAppBar(context, p),
                    SliverToBoxAdapter(child: _body(p)),
                    _relatedSliver(),
                    const SliverToBoxAdapter(child: SizedBox(height: 120)),
                  ],
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: _bottomBar(p),
                ),
              ],
            );
        }
      }),
    );
  }

  Widget _imageAppBar(BuildContext context, ProductModel p) {
    final gallery = p.gallery.isEmpty ? [p.imageUrl] : p.gallery;
    return SliverAppBar(
      expandedHeight: 340,
      pinned: true,
      backgroundColor: AppColors.background,
      surfaceTintColor: Colors.transparent,
      leading: _circleButton(Icons.arrow_back_rounded, () => Get.back()),
      flexibleSpace: FlexibleSpaceBar(
        background: Hero(
          tag: controller.heroTag,
          child: Stack(
            fit: StackFit.expand,
            children: [
              PageView.builder(
                itemCount: gallery.length,
                onPageChanged: controller.activeImage.call,
                itemBuilder: (_, i) => CachedImage(
                  url: gallery[i],
                  fit: BoxFit.cover,
                  fallbackIcon: Icons.shopping_bag_rounded,
                ),
              ),
              if (gallery.length > 1)
                Positioned(
                  bottom: 16,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Obx(() => AnimatedSmoothIndicator(
                          activeIndex: controller.activeImage.value,
                          count: gallery.length,
                          effect: const WormEffect(
                            dotHeight: 7,
                            dotWidth: 7,
                            activeDotColor: AppColors.primary,
                            dotColor: Colors.white70,
                          ),
                        )),
                  ),
                ),
              if (!p.inStock)
                Positioned(
                  top: 120,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppColors.navy800,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text('Currently out of stock',
                          style: AppTextStyles.buttonSmall
                              .copyWith(color: Colors.white)),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _circleButton(IconData icon, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Material(
        color: AppColors.surface,
        shape: const CircleBorder(),
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 40,
            height: 40,
            child: Icon(icon, size: 20, color: AppColors.ink),
          ),
        ),
      ),
    );
  }

  Widget _body(ProductModel p) {
    return Container(
      transform: Matrix4.translationValues(0, -18, 0),
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 8),
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (p.categoryName.isNotEmpty)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primaryTint,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(p.categoryName,
                      style: AppTextStyles.overline
                          .copyWith(color: AppColors.primary)),
                ),
              const Spacer(),
              if (p.rating > 0) _ratingPill(p),
            ],
          ),
          const SizedBox(height: 12),
          Text(p.name, style: AppTextStyles.h1)
              .animate()
              .fadeIn(duration: 300.ms)
              .moveY(begin: 8, end: 0),
          if (p.unit.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(p.unit, style: AppTextStyles.bodySmall),
          ],
          if (p.shopName != null) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.storefront_rounded,
                    size: 15, color: AppColors.inkMuted),
                const SizedBox(width: 5),
                Text('Sold by ${p.shopName}', style: AppTextStyles.caption),
              ],
            ),
          ],
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(Formatters.money(p.price), style: AppTextStyles.priceLarge),
              const SizedBox(width: 8),
              if (p.hasDiscount) ...[
                Padding(
                  padding: const EdgeInsets.only(bottom: 3),
                  child: Text(Formatters.money(p.mrp),
                      style: AppTextStyles.priceStrike),
                ),
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.successBg,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text('${p.discountPercent}% OFF',
                      style: AppTextStyles.overline
                          .copyWith(color: AppColors.success)),
                ),
              ],
            ],
          ),
          const Divider(height: 34),
          Text('Description', style: AppTextStyles.h3),
          const SizedBox(height: 8),
          Text(
            p.description.isEmpty
                ? 'Fresh from local shops near you, delivered in a Kshan.'
                : p.description,
            style: AppTextStyles.body.copyWith(color: AppColors.inkSecondary),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Text('Quantity', style: AppTextStyles.bodyStrong),
              const Spacer(),
              Obx(() => QuantityStepper(
                    quantity: controller.quantity.value,
                    filled: false,
                    onIncrement: controller.increment,
                    onDecrement: controller.decrement,
                  )),
            ],
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _ratingPill(ProductModel p) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.successBg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.star_rounded, size: 14, color: AppColors.success),
          const SizedBox(width: 3),
          Text('${p.rating.toStringAsFixed(1)}  (${p.ratingCount})',
              style: AppTextStyles.overline.copyWith(color: AppColors.success)),
        ],
      ),
    );
  }

  Widget _relatedSliver() {
    return SliverToBoxAdapter(
      child: Obx(() {
        if (controller.related.isEmpty) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            const SectionHeader(title: 'You might also like'),
            SizedBox(
              height: 262,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                itemCount: controller.related.length,
                separatorBuilder: (_, _) => const SizedBox(width: 14),
                itemBuilder: (_, i) => SizedBox(
                  width: 158,
                  child: ProductCard(
                    product: controller.related[i],
                    heroPrefix: 'related',
                  ),
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _bottomBar(ProductModel p) {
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
      child: Obx(() {
        final qty = controller.cartQuantity;
        if (!p.inStock) {
          return _disabledBar('Notify me when available');
        }
        if (qty > 0) {
          return Row(
            children: [
              Expanded(
                child: Container(
                  height: 54,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceAlt,
                    borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                  ),
                  child: QuantityStepper(
                    quantity: qty,
                    filled: false,
                    onIncrement: controller.incrementCart,
                    onDecrement: controller.decrementCart,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: _primaryButton(
                  'Go to Cart · ${Formatters.money(controller.product.value!.price * qty)}',
                  controller.goToCart,
                ),
              ),
            ],
          );
        }
        return _primaryButton(
          'Add to Cart · ${Formatters.money(p.price * controller.quantity.value)}',
          controller.addToCart,
        ).animate(key: ValueKey(controller.quantity.value)).shimmer(
              duration: 900.ms,
              color: Colors.white24,
            );
      }),
    );
  }

  Widget _primaryButton(String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 54,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradient,
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          boxShadow: AppColors.primaryGlow,
        ),
        child: Text(label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.button),
      ),
    );
  }

  Widget _disabledBar(String label) {
    return Container(
      height: 54,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.surfaceSunken,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
      ),
      child: Text(label,
          style: AppTextStyles.button.copyWith(color: AppColors.inkMuted)),
    );
  }
}
