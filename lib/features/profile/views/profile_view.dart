import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/cached_image.dart';
import '../controllers/profile_controller.dart';

class ProfileView extends GetView<ProfileController> {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceAlt,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Profile'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          _headerCard(),
          const SizedBox(height: 18),
          _group([
            _MenuItem(Icons.receipt_long_rounded, 'My orders',
                controller.openOrders),
            _MenuItem(Icons.location_on_outlined, 'Saved addresses',
                controller.openAddresses),
            _MenuItem(Icons.notifications_none_rounded, 'Notifications',
                controller.openNotifications),
          ]),
          const SizedBox(height: 14),
          _group([
            _MenuItem(Icons.headset_mic_rounded, 'Support',
                controller.openSupport),
            _MenuItem(Icons.info_outline_rounded, 'About THEEKKART',
                controller.openAbout),
          ]),
          const SizedBox(height: 14),
          _group([
            _MenuItem(Icons.logout_rounded, 'Log out', controller.confirmLogout,
                danger: true),
          ]),
          const SizedBox(height: 20),
          Center(
            child: Obx(() => Text(
                  '${AppConstants.appName} · ${controller.appVersion.value}',
                  style: AppTextStyles.caption,
                )),
          ),
          const SizedBox(height: 4),
          Center(
            child: Text('“${AppConstants.tagline}”',
                style: AppTextStyles.caption),
          ),
        ],
      ),
    );
  }

  Widget _headerCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: AppColors.navyGradient,
        borderRadius: BorderRadius.circular(AppTheme.radiusXl),
      ),
      child: Obx(() {
        final user = controller.userRx.value;
        return Row(
          children: [
            _avatar(user?.photoUrl, user?.initials ?? 'U'),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user?.name.isNotEmpty == true ? user!.name : 'THEEKKART user',
                    style: AppTextStyles.h3.copyWith(color: Colors.white),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    Formatters.phone(user?.phone ?? ''),
                    style: AppTextStyles.caption.copyWith(color: Colors.white70),
                  ),
                  if ((user?.email ?? '').isNotEmpty)
                    Text(
                      user!.email!,
                      style:
                          AppTextStyles.caption.copyWith(color: Colors.white54),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ),
            IconButton(
              onPressed: controller.editProfile,
              icon: const Icon(Icons.edit_rounded, color: Colors.white70),
            ),
          ],
        );
      }),
    );
  }

  Widget _avatar(String? photoUrl, String initials) {
    return Container(
      width: 60,
      height: 60,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: 0.15),
        border: Border.all(color: Colors.white24, width: 1.5),
      ),
      clipBehavior: Clip.antiAlias,
      child: (photoUrl != null && photoUrl.isNotEmpty)
          ? CachedImage(url: photoUrl, fit: BoxFit.cover)
          : Center(
              child: Text(initials,
                  style: AppTextStyles.h3.copyWith(color: Colors.white)),
            ),
    );
  }

  Widget _group(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            children[i],
            if (i != children.length - 1)
              const Divider(height: 1, indent: 52),
          ],
        ],
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  const _MenuItem(this.icon, this.label, this.onTap, {this.danger = false});
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final color = danger ? AppColors.error : AppColors.ink;
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, size: 20, color: danger ? AppColors.error : AppColors.inkSecondary),
      title: Text(label,
          style: AppTextStyles.bodyMedium.copyWith(color: color)),
      trailing: danger
          ? null
          : const Icon(Icons.chevron_right_rounded, color: AppColors.inkMuted),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(14)),
      ),
    );
  }
}
