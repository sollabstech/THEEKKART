import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_error_view.dart';
import '../../../core/widgets/category_card.dart';
import '../../../core/widgets/skeletons.dart';
import '../../home/controllers/home_controller.dart';
import '../controllers/categories_controller.dart';

class CategoriesView extends GetView<CategoriesController> {
  const CategoriesView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceAlt,
      appBar: AppBar(
        title: const Text('Shop by category'),
        backgroundColor: AppColors.surfaceAlt,
      ),
      body: Obx(() {
        switch (controller.state.value) {
          case ViewState.loading:
            return GridView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: 6,
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
                childAspectRatio: 1.15,
              ),
              itemBuilder: (_, _) => const Skeleton(
                child: SkeletonBox(
                    width: double.infinity, height: double.infinity, radius: 20),
              ),
            );
          case ViewState.error:
            return AppErrorView(onRetry: controller.load);
          case ViewState.ready:
            return RefreshIndicator(
              color: AppColors.primary,
              onRefresh: controller.refreshAll,
              child: AnimationLimiter(
                child: GridView.builder(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
                  itemCount: controller.categories.length,
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 14,
                    childAspectRatio: 1.15,
                  ),
                  itemBuilder: (context, i) {
                    final c = controller.categories[i];
                    return AnimationConfiguration.staggeredGrid(
                      position: i,
                      columnCount: 2,
                      duration: const Duration(milliseconds: 375),
                      child: ScaleAnimation(
                        scale: 0.9,
                        child: FadeInAnimation(
                          child: CategoryCard.grid(
                            category: c,
                            onTap: () => controller.open(c),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            );
        }
      }),
      bottomNavigationBar: _footerHint(),
    );
  }

  Widget _footerHint() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.storefront_rounded,
                size: 14, color: AppColors.inkMuted),
            const SizedBox(width: 6),
            Text('More local shops added every week',
                style: AppTextStyles.caption),
          ],
        ),
      ),
    );
  }
}
