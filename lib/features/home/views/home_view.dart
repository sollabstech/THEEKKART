import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_error_view.dart';
import '../../../core/widgets/count_badge.dart';
import '../../../core/widgets/product_card.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/skeletons.dart';
import '../../../data/models/product_model.dart';
import '../../main/controllers/main_controller.dart';
import '../controllers/home_controller.dart';
import 'widgets/banner_carousel.dart';
import 'widgets/home_categories_strip.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceAlt,
      body: SafeArea(
        bottom: false,
        child: Obx(() {
          switch (controller.state.value) {
            case ViewState.error:
              return AppErrorView(onRetry: controller.load);
            case ViewState.loading:
              return const _HomeSkeleton();
            case ViewState.ready:
              return RefreshIndicator(
                color: AppColors.primary,
                onRefresh: controller.refreshAll,
                child: CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(child: _Header(controller: controller)),
                    SliverToBoxAdapter(child: _SearchBar(controller: controller)),
                    const SliverToBoxAdapter(child: SizedBox(height: 8)),
                    SliverToBoxAdapter(
                      child: HomeCategoriesStrip(
                        categories: controller.categories,
                        onTap: controller.openCategory,
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: Obx(() => BannerCarousel(
                            banners: controller.banners.toList(),
                            onTap: controller.onBannerTap,
                          )),
                    ),
                    _railSliver('Popular Near You', controller.popular,
                        'popular'),
                    _railSliver('Featured Products', controller.featured,
                        'featured'),
                    _railSliver('Best Deals', controller.bestDeals,
                        'best_deals'),
                    _railSliver('Recently Added', controller.recent, 'recent'),
                    SliverToBoxAdapter(
                        child: _AskCard(onTap: controller.openAskTheekart)),
                    const SliverToBoxAdapter(child: SizedBox(height: 24)),
                  ],
                ),
              );
          }
        }),
      ),
    );
  }

  Widget _railSliver(String title, RxList<ProductModel> items, String filter) {
    return SliverToBoxAdapter(
      child: Obx(() {
        if (items.isEmpty) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            SectionHeader(
              title: title,
              onAction: () => controller.openSection(title, filter: filter),
            ),
            _ProductRail(items: items.toList(), heroPrefix: filter),
          ],
        );
      }),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.controller});
  final HomeController controller;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 12, 6),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${controller.greeting} 👋', style: AppTextStyles.caption),
                const SizedBox(height: 2),
                Text('Hi ${controller.userName}', style: AppTextStyles.h2),
                const SizedBox(height: 6),
                GestureDetector(
                  onTap: controller.openLocationPicker,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.location_on_rounded,
                          size: 15, color: AppColors.primary),
                      const SizedBox(width: 3),
                      Flexible(
                        child: Obx(() => Text(
                              controller.deliveryLocation.value,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.caption
                                  .copyWith(color: AppColors.ink),
                            )),
                      ),
                      const Icon(Icons.keyboard_arrow_down_rounded,
                          size: 16, color: AppColors.inkMuted),
                    ],
                  ),
                ),
              ],
            ),
          ),
          _IconButton(
            icon: Icons.notifications_none_rounded,
            onTap: controller.openNotifications,
            badge: Obx(() =>
                CountBadge(count: controller.unreadNotifications.value)),
          ),
          const SizedBox(width: 6),
          _IconButton(
            icon: Icons.person_outline_rounded,
            onTap: () => MainController.to.changeTab(MainController.profile),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 350.ms).moveY(begin: -8, end: 0);
  }
}

class _IconButton extends StatelessWidget {
  const _IconButton({required this.icon, required this.onTap, this.badge});
  final IconData icon;
  final VoidCallback onTap;
  final Widget? badge;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            Icon(icon, size: 21, color: AppColors.ink),
            if (badge != null) Positioned(top: 4, right: 4, child: badge!),
          ],
        ),
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar({required this.controller});
  final HomeController controller;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 6),
      child: GestureDetector(
        onTap: controller.openSearch,
        child: Hero(
          tag: 'search-bar',
          child: Material(
            color: Colors.transparent,
            child: Container(
              height: 52,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                border: Border.all(color: AppColors.border),
                boxShadow: AppColors.softShadow,
              ),
              child: Row(
                children: [
                  const Icon(Icons.search_rounded, color: AppColors.inkMuted),
                  const SizedBox(width: 10),
                  Text('Search products, categories…',
                      style: AppTextStyles.body
                          .copyWith(color: AppColors.inkMuted)),
                ],
              ),
            ),
          ),
        ),
      ),
    ).animate().fadeIn(delay: 100.ms).moveY(begin: 8, end: 0);
  }
}

class _ProductRail extends StatelessWidget {
  const _ProductRail({required this.items, required this.heroPrefix});
  final List<ProductModel> items;
  final String heroPrefix;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 262,
      child: AnimationLimiter(
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
          itemCount: items.length,
          separatorBuilder: (_, _) => const SizedBox(width: 14),
          itemBuilder: (context, i) => AnimationConfiguration.staggeredList(
            position: i,
            duration: const Duration(milliseconds: 350),
            child: SlideAnimation(
              horizontalOffset: 40,
              child: FadeInAnimation(
                child: SizedBox(
                  width: 158,
                  child: ProductCard(
                    product: items[i],
                    heroPrefix: heroPrefix,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AskCard extends StatelessWidget {
  const _AskCard({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: AppColors.navyGradient,
            borderRadius: BorderRadius.circular(AppTheme.radiusLg),
          ),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.travel_explore_rounded,
                    color: Colors.white),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Can't find what you need?",
                        style: AppTextStyles.bodyStrong
                            .copyWith(color: Colors.white)),
                    const SizedBox(height: 2),
                    Text('Ask THEEKKART and we’ll source it locally.',
                        style: AppTextStyles.caption
                            .copyWith(color: Colors.white70)),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_rounded,
                  color: Colors.white, size: 18),
            ],
          ),
        ),
      ),
    );
  }
}

class _HomeSkeleton extends StatelessWidget {
  const _HomeSkeleton();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      children: [
        Skeleton(
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    SkeletonBox(width: 120, height: 12),
                    SizedBox(height: 10),
                    SkeletonBox(width: 180, height: 18),
                  ],
                ),
              ),
              const SkeletonBox(width: 42, height: 42, radius: 14),
            ],
          ),
        ),
        const SizedBox(height: 20),
        const Skeleton(
            child: SkeletonBox(width: double.infinity, height: 52, radius: 14)),
        const SizedBox(height: 20),
        SizedBox(
          height: 92,
          child: Skeleton(
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: 6,
              separatorBuilder: (_, _) => const SizedBox(width: 16),
              itemBuilder: (_, _) => const CategoryChipSkeleton(),
            ),
          ),
        ),
        const SizedBox(height: 16),
        const Skeleton(
            child:
                SkeletonBox(width: double.infinity, height: 150, radius: 18)),
        const SizedBox(height: 20),
        const Skeleton(child: SkeletonBox(width: 160, height: 16)),
        const SizedBox(height: 14),
        SizedBox(
          height: 250,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: 4,
            separatorBuilder: (_, _) => const SizedBox(width: 14),
            itemBuilder: (_, _) =>
                const SizedBox(width: 158, child: ProductCardSkeleton()),
          ),
        ),
      ],
    );
  }
}
