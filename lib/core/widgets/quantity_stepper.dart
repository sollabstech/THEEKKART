import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../theme/app_theme.dart';

/// Animated `[-]  n  [+]` control. The number cross-fades + slides on change so
/// quantity edits feel alive. Used in the cart, product details and product
/// cards (as the "added" state of the add button).
class QuantityStepper extends StatelessWidget {
  const QuantityStepper({
    super.key,
    required this.quantity,
    required this.onIncrement,
    required this.onDecrement,
    this.min = 1,
    this.max = 99,
    this.dense = false,
    this.filled = true,
  });

  final int quantity;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final int min;
  final int max;
  final bool dense;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final h = dense ? 32.0 : 40.0;
    final iconSize = dense ? 16.0 : 18.0;

    return Container(
      height: h,
      decoration: BoxDecoration(
        gradient: filled ? AppColors.primaryGradient : null,
        color: filled ? null : AppColors.surface,
        border: filled ? null : Border.all(color: AppColors.primary, width: 1.4),
        borderRadius: BorderRadius.circular(AppTheme.radiusSm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _Btn(
            icon: Icons.remove_rounded,
            size: iconSize,
            height: h,
            color: filled ? Colors.white : AppColors.primary,
            onTap: onDecrement,
          ),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            transitionBuilder: (child, anim) => FadeTransition(
              opacity: anim,
              child: SlideTransition(
                position: Tween(
                  begin: const Offset(0, 0.4),
                  end: Offset.zero,
                ).animate(anim),
                child: child,
              ),
            ),
            child: Container(
              key: ValueKey(quantity),
              constraints: BoxConstraints(minWidth: dense ? 22 : 28),
              alignment: Alignment.center,
              child: Text(
                '$quantity',
                style: (dense ? AppTextStyles.buttonSmall : AppTextStyles.button)
                    .copyWith(
                  color: filled ? Colors.white : AppColors.primary,
                ),
              ),
            ),
          ),
          _Btn(
            icon: Icons.add_rounded,
            size: iconSize,
            height: h,
            color: filled ? Colors.white : AppColors.primary,
            onTap: onIncrement,
          ),
        ],
      ),
    );
  }
}

class _Btn extends StatelessWidget {
  const _Btn({
    required this.icon,
    required this.onTap,
    required this.color,
    required this.size,
    required this.height,
  });

  final IconData icon;
  final VoidCallback onTap;
  final Color color;
  final double size;
  final double height;

  @override
  Widget build(BuildContext context) {
    return InkResponse(
      onTap: onTap,
      radius: 22,
      child: SizedBox(
        width: height,
        height: height,
        child: Icon(icon, size: size, color: color),
      ),
    );
  }
}
