import 'package:flutter/material.dart';

import '../../data/models/category_model.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../theme/app_theme.dart';

/// Category tile. Two shapes:
///  * [CategoryCard.chip]  – compact, for the Home horizontal strip
///  * [CategoryCard.grid]  – larger, for the Categories screen grid
class CategoryCard extends StatelessWidget {
  const CategoryCard.chip({
    super.key,
    required this.category,
    required this.onTap,
  }) : _grid = false;

  const CategoryCard.grid({
    super.key,
    required this.category,
    required this.onTap,
  }) : _grid = true;

  final CategoryModel category;
  final VoidCallback onTap;
  final bool _grid;

  @override
  Widget build(BuildContext context) {
    return _grid ? _buildGrid() : _buildChip();
  }

  Widget _buildChip() {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 74,
        child: Column(
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: category.color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(AppTheme.radiusLg),
              ),
              child: Icon(category.icon, color: category.color, size: 28),
            ),
            const SizedBox(height: 6),
            Text(
              category.name,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.caption.copyWith(color: AppColors.ink),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGrid() {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppTheme.radiusLg),
          border: Border.all(color: AppColors.border),
          boxShadow: AppColors.softShadow,
        ),
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: category.color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              ),
              child: Icon(category.icon, color: category.color, size: 24),
            ),
            const SizedBox(height: 12),
            Text(
              category.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.bodyStrong,
            ),
            const SizedBox(height: 2),
            Text(
              category.productCount > 0
                  ? '${category.productCount} items'
                  : 'Explore',
              style: AppTextStyles.caption,
            ),
          ],
        ),
      ),
    );
  }
}
