import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/view_state.dart';
import '../../../core/widgets/app_empty_view.dart';
import '../../../core/widgets/app_error_view.dart';
import '../../../core/widgets/skeletons.dart';
import '../../../data/models/notification_model.dart';
import '../controllers/notifications_controller.dart';

class NotificationsView extends GetView<NotificationsController> {
  const NotificationsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceAlt,
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          Obx(() => controller.unread == 0
              ? const SizedBox.shrink()
              : TextButton(
                  onPressed: controller.markAllRead,
                  child: const Text('Mark all read'),
                )),
        ],
      ),
      body: Obx(() {
        switch (controller.state.value) {
          case ViewState.loading:
            return const SkeletonList(itemCount: 6);
          case ViewState.error:
            return const AppErrorView();
          case ViewState.ready:
            if (controller.items.isEmpty) {
              return const AppEmptyView(
                icon: Icons.notifications_off_rounded,
                title: AppStrings.emptyNotifsTitle,
                message: AppStrings.emptyNotifsBody,
              );
            }
            return AnimationLimiter(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                itemCount: controller.items.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, i) {
                  final n = controller.items[i];
                  return AnimationConfiguration.staggeredList(
                    position: i,
                    duration: const Duration(milliseconds: 300),
                    child: SlideAnimation(
                      verticalOffset: 20,
                      child: FadeInAnimation(
                        child: _tile(n),
                      ),
                    ),
                  );
                },
              ),
            );
        }
      }),
    );
  }

  Widget _tile(NotificationModel n) {
    return GestureDetector(
      onTap: () => controller.onTap(n),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: n.isRead ? AppColors.surface : AppColors.primaryTint,
          borderRadius: BorderRadius.circular(AppTheme.radiusLg),
          border: Border.all(
            color: n.isRead ? AppColors.border : AppColors.primary.withValues(alpha: 0.3),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: n.type.color.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(n.type.icon, size: 18, color: n.type.color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(n.title,
                            style: AppTextStyles.bodyStrong,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis),
                      ),
                      if (!n.isRead)
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(n.body, style: AppTextStyles.bodySmall),
                  const SizedBox(height: 6),
                  Text(Formatters.friendlyDate(n.createdAt),
                      style: AppTextStyles.caption),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
