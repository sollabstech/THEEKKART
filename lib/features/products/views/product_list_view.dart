import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/ui_helpers.dart';
import '../../../core/widgets/app_empty_view.dart';
import '../../../core/widgets/app_error_view.dart';
import '../../../core/widgets/product_card.dart';
import '../../../core/widgets/skeletons.dart';
import '../../../data/repositories/catalog_repository.dart';
import '../../home/controllers/home_controller.dart';
import '../controllers/product_list_controller.dart';

class ProductListView extends GetView<ProductListController> {
  const ProductListView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceAlt,
      appBar: AppBar(
        title: Obx(() => Text(controller.title.value)),
        actions: [
          IconButton(
            onPressed: _openSortSheet,
            icon: const Icon(Icons.tune_rounded),
            tooltip: 'Sort',
          ),
        ],
      ),
      body: Obx(() {
        switch (controller.state.value) {
          case ViewState.loading:
            return const ProductGridSkeleton(count: 6);
          case ViewState.error:
            return AppErrorView(onRetry: controller.load);
          case ViewState.ready:
            if (controller.products.isEmpty) {
              return AppEmptyView(
                icon: Icons.inventory_2_outlined,
                title: 'Nothing here yet',
                message:
                    'We couldn’t find products in this list. Try asking THEEKKART.',
                ctaLabel: AppStrings.noSearchResultsCta,
                onCta: () => Get.toNamed(AppRoutes.askTheekart),
              );
            }
            return RefreshIndicator(
              color: AppColors.primary,
              onRefresh: controller.refreshAll,
              child: Column(
                children: [
                  _sortBar(),
                  Expanded(
                    child: AnimationLimiter(
                      child: GridView.builder(
                        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                        itemCount: controller.products.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 14,
                          crossAxisSpacing: 14,
                          childAspectRatio: 0.62,
                        ),
                        itemBuilder: (context, i) {
                          return AnimationConfiguration.staggeredGrid(
                            position: i,
                            columnCount: 2,
                            duration: const Duration(milliseconds: 350),
                            child: ScaleAnimation(
                              scale: 0.92,
                              child: FadeInAnimation(
                                child: ProductCard(
                                  product: controller.products[i],
                                  heroPrefix: 'list',
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            );
        }
      }),
    );
  }

  Widget _sortBar() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 6, 20, 10),
        child: Obx(() => GestureDetector(
              onTap: _openSortSheet,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.swap_vert_rounded,
                        size: 16, color: AppColors.primary),
                    const SizedBox(width: 6),
                    Text(_sortLabel(controller.sort.value),
                        style: AppTextStyles.buttonSmall),
                  ],
                ),
              ),
            )),
      ),
    );
  }

  void _openSortSheet() {
    UiHelpers.sheet(
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Sort by', style: AppTextStyles.h3),
            const SizedBox(height: 8),
            ...ProductSort.values.map((s) => Obx(() {
                  final selected = controller.sort.value == s;
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(_sortLabel(s),
                        style: selected
                            ? AppTextStyles.bodyStrong
                                .copyWith(color: AppColors.primary)
                            : AppTextStyles.body),
                    trailing: selected
                        ? const Icon(Icons.check_rounded,
                            color: AppColors.primary)
                        : null,
                    onTap: () {
                      controller.changeSort(s);
                      Get.back();
                    },
                  );
                })),
          ],
        ),
      ),
    );
  }

  String _sortLabel(ProductSort s) => switch (s) {
        ProductSort.relevance => 'Relevance',
        ProductSort.priceLowHigh => 'Price: Low to High',
        ProductSort.priceHighLow => 'Price: High to Low',
        ProductSort.discount => 'Biggest discount',
        ProductSort.newest => 'Newest first',
      };
}
