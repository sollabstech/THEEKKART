import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

import '../../../../core/widgets/category_card.dart';
import '../../../../data/models/category_model.dart';

/// Horizontally scrolling category chips shown near the top of Home. Chips
/// animate in with a staggered slide.
class HomeCategoriesStrip extends StatelessWidget {
  const HomeCategoriesStrip({
    super.key,
    required this.categories,
    required this.onTap,
  });

  final List<CategoryModel> categories;
  final void Function(CategoryModel) onTap;

  @override
  Widget build(BuildContext context) {
    if (categories.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 6, bottom: 4),
      child: SizedBox(
        height: 104,
        child: AnimationLimiter(
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: categories.length,
            separatorBuilder: (_, _) => const SizedBox(width: 14),
            itemBuilder: (context, i) => AnimationConfiguration.staggeredList(
              position: i,
              duration: const Duration(milliseconds: 350),
              child: SlideAnimation(
                horizontalOffset: 36,
                child: FadeInAnimation(
                  child: CategoryCard.chip(
                    category: categories[i],
                    onTap: () => onTap(categories[i]),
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
