import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/count_badge.dart';
import '../../cart/controllers/cart_controller.dart';
import '../../categories/views/categories_view.dart';
import '../../home/views/home_view.dart';
import '../../orders/views/orders_view.dart';
import '../../profile/views/profile_view.dart';
import '../../cart/views/cart_view.dart';
import '../controllers/main_controller.dart';

class MainView extends GetView<MainController> {
  const MainView({super.key});

  static const _tabs = [
    HomeView(),
    CategoriesView(),
    CartView(),
    OrdersView(),
    ProfileView(),
  ];

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (controller.tabIndex.value != MainController.home) {
          controller.goHome();
        }
      },
      child: Scaffold(
        body: Obx(() => IndexedStack(
              index: controller.tabIndex.value,
              children: _tabs,
            )),
        bottomNavigationBar: const _BottomBar(),
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar();

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<MainController>();
    final cart = Get.find<CartController>();

    const items = <({IconData icon, IconData active, String label})>[
      (
        icon: Icons.home_outlined,
        active: Icons.home_rounded,
        label: 'Home'
      ),
      (
        icon: Icons.grid_view_outlined,
        active: Icons.grid_view_rounded,
        label: 'Categories'
      ),
      (
        icon: Icons.shopping_cart_outlined,
        active: Icons.shopping_cart_rounded,
        label: 'Cart'
      ),
      (
        icon: Icons.receipt_long_outlined,
        active: Icons.receipt_long_rounded,
        label: 'Orders'
      ),
      (
        icon: Icons.person_outline_rounded,
        active: Icons.person_rounded,
        label: 'Profile'
      ),
    ];

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 20,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
          child: Obx(() {
            final index = controller.tabIndex.value;
            return Row(
              children: List.generate(items.length, (i) {
                final selected = i == index;
                final it = items[i];
                final isCart = i == MainController.cart;
                return Expanded(
                  child: InkWell(
                    onTap: () => controller.changeTab(i),
                    borderRadius: BorderRadius.circular(16),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOut,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 5),
                            decoration: BoxDecoration(
                              color: selected
                                  ? AppColors.primaryTint
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                Icon(
                                  selected ? it.active : it.icon,
                                  size: 22,
                                  color: selected
                                      ? AppColors.primary
                                      : AppColors.inkMuted,
                                ),
                                if (isCart)
                                  Positioned(
                                    right: -8,
                                    top: -6,
                                    child: Obx(() =>
                                        CountBadge(count: cart.count)),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            it.label,
                            style: AppTextStyles.overline.copyWith(
                              color: selected
                                  ? AppColors.primary
                                  : AppColors.inkMuted,
                              fontSize: 9.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            );
          }),
        ),
      ),
    );
  }
}
