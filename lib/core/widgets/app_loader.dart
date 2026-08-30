import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

/// Small branded spinner (an orange ring with the THEEKKART dot pulsing).
class AppLoader extends StatefulWidget {
  const AppLoader({super.key, this.size = 34, this.label});
  final double size;
  final String? label;

  @override
  State<AppLoader> createState() => _AppLoaderState();
}

class _AppLoaderState extends State<AppLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        RotationTransition(
          turns: _c,
          child: SizedBox(
            width: widget.size,
            height: widget.size,
            child: CircularProgressIndicator(
              strokeWidth: 3,
              valueColor: const AlwaysStoppedAnimation(AppColors.primary),
              backgroundColor: AppColors.primary.withValues(alpha: 0.15),
            ),
          ),
        ),
        if (widget.label != null) ...[
          const SizedBox(height: 12),
          Text(widget.label!, style: AppTextStyles.bodySmall),
        ],
      ],
    );
  }
}

/// Centered loader for full-page loading states.
class AppLoaderView extends StatelessWidget {
  const AppLoaderView({super.key, this.label});
  final String? label;

  @override
  Widget build(BuildContext context) =>
      Center(child: AppLoader(label: label));
}

/// Blocking overlay used during submit actions (place order, save address…).
class LoadingOverlay extends StatelessWidget {
  const LoadingOverlay({super.key, required this.isLoading, required this.child, this.message});

  final bool isLoading;
  final Widget child;
  final String? message;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        if (isLoading)
          Positioned.fill(
            child: ColoredBox(
              color: Colors.black.withValues(alpha: 0.35),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 28, vertical: 24),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: AppLoader(label: message),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
