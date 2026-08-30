import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

/// Small red count pill for the cart / notification icons. Bounces whenever
/// [count] increases.
class CountBadge extends StatefulWidget {
  const CountBadge({
    super.key,
    required this.count,
    this.color = AppColors.primary,
    this.alignment = const Alignment(1.6, -1.5),
  });

  final int count;
  final Color color;
  final Alignment alignment;

  @override
  State<CountBadge> createState() => _CountBadgeState();
}

class _CountBadgeState extends State<CountBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
    lowerBound: 0.0,
    upperBound: 1.0,
    value: 1.0,
  );

  @override
  void didUpdateWidget(covariant CountBadge old) {
    super.didUpdateWidget(old);
    if (widget.count > old.count) {
      _c.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.count <= 0) return const SizedBox.shrink();
    final scale = Tween(begin: 0.6, end: 1.0)
        .chain(CurveTween(curve: Curves.elasticOut))
        .animate(_c);

    return Align(
      alignment: widget.alignment,
      child: ScaleTransition(
        scale: scale,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
          constraints: const BoxConstraints(minWidth: 17, minHeight: 17),
          decoration: BoxDecoration(
            color: widget.color,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white, width: 1.5),
          ),
          alignment: Alignment.center,
          child: Text(
            widget.count > 99 ? '99+' : '${widget.count}',
            style: AppTextStyles.overline.copyWith(
              color: Colors.white,
              fontSize: 9.5,
              height: 1,
            ),
          ),
        ),
      ),
    );
  }
}
