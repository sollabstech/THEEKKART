import 'package:flutter/material.dart';

import '../../data/models/order_model.dart';
import '../constants/app_strings.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

/// Animated vertical progress tracker: Received → Confirmed → Preparing →
/// Out for Delivery → Delivered. Cancelled orders show a distinct state.
class OrderStatusWidget extends StatelessWidget {
  const OrderStatusWidget({super.key, required this.status, this.updatedAt});

  final OrderStatus status;
  final DateTime? updatedAt;

  @override
  Widget build(BuildContext context) {
    if (status == OrderStatus.cancelled) return const _CancelledState();

    final currentIndex = status.flowIndex;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: status.color.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              Icon(status.icon, color: status.color, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  AppStrings.orderStatusLine[status.key] ?? status.label,
                  style: AppTextStyles.bodyStrong
                      .copyWith(color: status.color),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        ...List.generate(OrderStatus.flow.length, (i) {
          final step = OrderStatus.flow[i];
          final done = i < currentIndex;
          final active = i == currentIndex;
          return _StepRow(
            step: step,
            done: done,
            active: active,
            isLast: i == OrderStatus.flow.length - 1,
            timestamp: active ? updatedAt : null,
          );
        }),
      ],
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({
    required this.step,
    required this.done,
    required this.active,
    required this.isLast,
    this.timestamp,
  });

  final OrderStatus step;
  final bool done;
  final bool active;
  final bool isLast;
  final DateTime? timestamp;

  @override
  Widget build(BuildContext context) {
    final color = (done || active) ? step.color : AppColors.inkDisabled;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              _Dot(color: color, filled: done || active, pulse: active,
                  icon: done ? Icons.check_rounded : step.icon),
              if (!isLast)
                Expanded(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 500),
                    width: 2.5,
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    color: done ? step.color : AppColors.border,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 14),
          Padding(
            padding: EdgeInsets.only(bottom: isLast ? 0 : 22, top: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  step.label,
                  style: AppTextStyles.bodyStrong.copyWith(
                    color: (done || active)
                        ? AppColors.ink
                        : AppColors.inkMuted,
                  ),
                ),
                if (active) ...[
                  const SizedBox(height: 2),
                  Text(
                    AppStrings.orderStatusLine[step.key] ?? 'In progress',
                    style: AppTextStyles.caption,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Dot extends StatefulWidget {
  const _Dot({
    required this.color,
    required this.filled,
    required this.pulse,
    required this.icon,
  });

  final Color color;
  final bool filled;
  final bool pulse;
  final IconData icon;

  @override
  State<_Dot> createState() => _DotState();
}

class _DotState extends State<_Dot> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void initState() {
    super.initState();
    if (widget.pulse) _c.repeat();
  }

  @override
  void didUpdateWidget(covariant _Dot old) {
    super.didUpdateWidget(old);
    if (widget.pulse && !_c.isAnimating) {
      _c.repeat();
    } else if (!widget.pulse && _c.isAnimating) {
      _c.stop();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 34,
      height: 34,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (widget.pulse)
            FadeTransition(
              opacity:
                  Tween(begin: 0.5, end: 0.0).animate(_c),
              child: ScaleTransition(
                scale: Tween(begin: 0.7, end: 1.6).animate(
                  CurvedAnimation(parent: _c, curve: Curves.easeOut),
                ),
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: widget.color.withValues(alpha: 0.5),
                  ),
                ),
              ),
            ),
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: widget.filled ? widget.color : AppColors.surface,
              border: Border.all(color: widget.color, width: 2),
            ),
            child: Icon(
              widget.icon,
              size: 15,
              color: widget.filled ? Colors.white : widget.color,
            ),
          ),
        ],
      ),
    );
  }
}

class _CancelledState extends StatelessWidget {
  const _CancelledState();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.errorBg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          const Icon(Icons.cancel_rounded, color: AppColors.error),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Order cancelled',
                    style: AppTextStyles.bodyStrong
                        .copyWith(color: AppColors.error)),
                const SizedBox(height: 2),
                Text(
                  'If this wasn’t you, contact support and we’ll help.',
                  style: AppTextStyles.caption,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
