import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_empty_view.dart';
import '../../../core/widgets/cached_image.dart';
import '../../../core/widgets/skeletons.dart';
import '../../../data/models/product_model.dart';
import '../controllers/search_controller.dart';

class SearchView extends GetView<SearchPageController> {
  const SearchView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        titleSpacing: 0,
        title: Hero(
          tag: 'search-bar',
          child: Material(
            color: Colors.transparent,
            child: Container(
              height: 44,
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: AppColors.surfaceAlt,
                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  const Icon(Icons.search_rounded,
                      size: 20, color: AppColors.inkMuted),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: controller.textCtrl,
                      autofocus: true,
                      textInputAction: TextInputAction.search,
                      onChanged: controller.onChanged,
                      onSubmitted: controller.submit,
                      style: AppTextStyles.body,
                      decoration: const InputDecoration(
                        isDense: true,
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        hintText: 'Search products, categories…',
                      ),
                    ),
                  ),
                  Obx(() => controller.query.value.isEmpty
                      ? const SizedBox.shrink()
                      : GestureDetector(
                          onTap: controller.clear,
                          child: const Icon(Icons.close_rounded,
                              size: 18, color: AppColors.inkMuted),
                        )),
                ],
              ),
            ),
          ),
        ),
      ),
      body: Obx(() {
        switch (controller.phase.value) {
          case SearchPhase.idle:
            return _recent();
          case SearchPhase.searching:
            return const SkeletonList(itemCount: 6);
          case SearchPhase.empty:
            return AppEmptyView(
              icon: Icons.search_off_rounded,
              title: AppStrings.noSearchResults,
              message:
                  'We couldn’t find anything for “${controller.query.value}”.',
              ctaLabel: AppStrings.noSearchResultsCta,
              onCta: controller.openAskTheekart,
            );
          case SearchPhase.results:
            return _results();
        }
      }),
    );
  }

  Widget _recent() {
    return Obx(() {
      if (controller.recent.isEmpty) {
        return _hint();
      }
      return ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
        children: [
          Row(
            children: [
              Text('Recent searches', style: AppTextStyles.subtitle),
              const Spacer(),
              TextButton(
                onPressed: controller.clearRecent,
                child: const Text('Clear'),
              ),
            ],
          ),
          const SizedBox(height: 4),
          ...controller.recent.map((q) => ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.history_rounded,
                    color: AppColors.inkMuted),
                title: Text(q, style: AppTextStyles.body),
                trailing: const Icon(Icons.north_west_rounded,
                    size: 16, color: AppColors.inkMuted),
                onTap: () => controller.useRecent(q),
              )),
        ],
      );
    });
  }

  Widget _hint() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.search_rounded,
                size: 44, color: AppColors.inkDisabled),
            const SizedBox(height: 12),
            Text('What do you need today?',
                style: AppTextStyles.h3, textAlign: TextAlign.center),
            const SizedBox(height: 6),
            Text('Try “milk”, “paracetamol”, or “bakery”.',
                style: AppTextStyles.bodySmall, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  Widget _results() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      children: [
        if (controller.categories.isNotEmpty) ...[
          Text('Categories', style: AppTextStyles.subtitle),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: controller.categories
                .map((c) => ActionChip(
                      avatar: Icon(c.icon, size: 16, color: c.color),
                      label: Text(c.name),
                      onPressed: () => controller.openCategory(c),
                    ))
                .toList(),
          ),
          const SizedBox(height: 20),
        ],
        if (controller.products.isNotEmpty) ...[
          Text('Products (${controller.products.length})',
              style: AppTextStyles.subtitle),
          const SizedBox(height: 4),
          ...controller.products.map(_productRow),
        ],
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surfaceAlt,
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          ),
          child: Column(
            children: [
              Text('Didn’t find it?',
                  style: AppTextStyles.bodyStrong),
              const SizedBox(height: 4),
              Text('Ask THEEKKART to source it from a local shop.',
                  style: AppTextStyles.caption, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              AppButton(
                label: AppStrings.noSearchResultsCta,
                variant: AppButtonVariant.secondary,
                expand: false,
                onPressed: controller.openAskTheekart,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _productRow(ProductModel product) {
    return InkWell(
      onTap: () => controller.openProduct(product),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            CachedImage(
              url: product.imageUrl,
              width: 56,
              height: 56,
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              fallbackIcon: Icons.shopping_bag_rounded,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(product.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodyStrong),
                  const SizedBox(height: 2),
                  Text('${product.categoryName} · ${product.unit}',
                      style: AppTextStyles.caption),
                ],
              ),
            ),
            Text(Formatters.money(product.price), style: AppTextStyles.price),
          ],
        ),
      ),
    );
  }
}
