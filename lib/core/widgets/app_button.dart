import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../theme/app_theme.dart';

enum AppButtonVariant { primary, secondary, ghost }

/// The single button used across THEEKKART. Handles a loading state and a
/// subtle press-scale so every tap feels responsive.
class AppButton extends StatefulWidget {
  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.icon,
    this.isLoading = false,
    this.expand = true,
    this.height = 54,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final IconData? icon;
  final bool isLoading;
  final bool expand;
  final double height;

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> {
  bool _pressed = false;

  bool get _enabled => widget.onPressed != null && !widget.isLoading;

  @override
  Widget build(BuildContext context) {
    final isPrimary = widget.variant == AppButtonVariant.primary;
    final isGhost = widget.variant == AppButtonVariant.ghost;

    final fg = isPrimary
        ? AppColors.inkOnPrimary
        : isGhost
            ? AppColors.primary
            : AppColors.navy800;

    final decoration = BoxDecoration(
      gradient: isPrimary && _enabled ? AppColors.primaryGradient : null,
      color: isPrimary
          ? (_enabled ? null : AppColors.inkDisabled)
          : isGhost
              ? Colors.transparent
              : AppColors.surface,
      borderRadius: BorderRadius.circular(AppTheme.radiusMd),
      border: widget.variant == AppButtonVariant.secondary
          ? Border.all(color: AppColors.border, width: 1.4)
          : null,
      boxShadow: isPrimary && _enabled ? AppColors.primaryGlow : null,
    );

    return GestureDetector(
      onTapDown: _enabled ? (_) => setState(() => _pressed = true) : null,
      onTapUp: _enabled ? (_) => setState(() => _pressed = false) : null,
      onTapCancel: _enabled ? () => setState(() => _pressed = false) : null,
      onTap: _enabled ? widget.onPressed : null,
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: widget.expand ? double.infinity : null,
          height: widget.height,
          alignment: Alignment.center,
          padding: EdgeInsets.symmetric(horizontal: widget.expand ? 16 : 24),
          decoration: decoration,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: widget.isLoading
                ? SizedBox(
                    key: const ValueKey('loading'),
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.4,
                      valueColor: AlwaysStoppedAnimation(fg),
                    ),
                  )
                : Row(
                    key: const ValueKey('label'),
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (widget.icon != null) ...[
                        Icon(widget.icon, size: 20, color: fg),
                        const SizedBox(width: 8),
                      ],
                      Flexible(
                        child: Text(
                          widget.label,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.button.copyWith(color: fg),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
