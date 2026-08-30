import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_empty_view.dart';
import '../../../core/widgets/app_error_view.dart';
import '../../../core/widgets/order_card.dart';
import '../../../core/widgets/skeletons.dart';
import '../../home/controllers/home_controller.dart';
import '../../main/controllers/main_controller.dart';
import '../controllers/orders_controller.dart';

class OrdersView extends GetView<OrdersController> {
  const OrdersView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceAlt,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('My orders'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(50),
          child: Obx(() => _filterBar()),
        ),
      ),
      body: Obx(() {
        switch (controller.state.value) {
          case ViewState.loading:
            return const SkeletonList(itemCount: 4, item: ListTileSkeleton(lines: 3));
          case ViewState.error:
            return AppErrorView(onRetry: controller.refreshAll);
          case ViewState.ready:
            final orders = controller.orders;
            if (orders.isEmpty) {
              return AppEmptyView(
                icon: Icons.receipt_long_rounded,
                title: controller.filter.value == OrderFilter.active
                    ? 'No active orders'
                    : AppStrings.emptyOrdersTitle,
                message: AppStrings.emptyOrdersBody,
                ctaLabel: 'Start shopping',
                onCta: () => MainController.to.goHome(),
              );
            }
            return RefreshIndicator(
              color: AppColors.primary,
              onRefresh: controller.refreshAll,
              child: AnimationLimiter(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                  itemCount: orders.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, i) =>
                      AnimationConfiguration.staggeredList(
                    position: i,
                    duration: const Duration(milliseconds: 320),
                    child: SlideAnimation(
                      verticalOffset: 24,
                      child: FadeInAnimation(
                        child: OrderCard(
                          order: orders[i],
                          onTap: () => controller.open(orders[i]),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
        }
      }),
    );
  }

  Widget _filterBar() {
    return Container(
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: Row(
        children: [
          _chip('Active', OrderFilter.active, count: controller.activeCount),
          const SizedBox(width: 8),
          _chip('All orders', OrderFilter.all),
        ],
      ),
    );
  }

  Widget _chip(String label, OrderFilter value, {int? count}) {
    final selected = controller.filter.value == value;
    return GestureDetector(
      onTap: () => controller.setFilter(value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Text(
          count != null && count > 0 ? '$label ($count)' : label,
          style: AppTextStyles.buttonSmall.copyWith(
            color: selected ? Colors.white : AppColors.inkSecondary,
          ),
        ),
      ),
    );
  }
}
