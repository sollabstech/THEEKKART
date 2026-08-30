import 'package:flutter/material.dart';

import '../../data/models/address_model.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../theme/app_theme.dart';

/// Address row used in the address book and the checkout picker.
class AddressCard extends StatelessWidget {
  const AddressCard({
    super.key,
    required this.address,
    this.selected = false,
    this.selectable = false,
    this.onTap,
    this.onEdit,
    this.onDelete,
    this.onSetDefault,
  });

  final AddressModel address;
  final bool selected;
  final bool selectable;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onSetDefault;

  IconData get _icon => switch (address.label) {
        AddressLabel.home => Icons.home_rounded,
        AddressLabel.work => Icons.work_rounded,
        AddressLabel.other => Icons.location_on_rounded,
      };

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        border: Border.all(
          color: selected ? AppColors.primary : AppColors.border,
          width: selected ? 1.6 : 1,
        ),
        boxShadow: selected ? AppColors.softShadow : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppTheme.radiusLg),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: AppColors.primaryTint,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(_icon, size: 18, color: AppColors.primary),
                    ),
                    const SizedBox(width: 10),
                    Text(address.label.display, style: AppTextStyles.bodyStrong),
                    const SizedBox(width: 8),
                    if (address.isDefault) _tag('DEFAULT'),
                    const Spacer(),
                    if (selectable)
                      Icon(
                        selected
                            ? Icons.radio_button_checked_rounded
                            : Icons.radio_button_unchecked_rounded,
                        color: selected
                            ? AppColors.primary
                            : AppColors.inkDisabled,
                        size: 22,
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(address.oneLine, style: AppTextStyles.bodySmall),
                if ((address.receiverPhone ?? '').isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text('Phone: ${address.receiverPhone}',
                      style: AppTextStyles.caption),
                ],
                if (onEdit != null || onDelete != null || onSetDefault != null)
                  ...[
                  const Divider(height: 22),
                  Row(
                    children: [
                      if (onSetDefault != null && !address.isDefault)
                        _action(Icons.push_pin_outlined, 'Set default',
                            onSetDefault!),
                      if (onEdit != null)
                        _action(Icons.edit_outlined, 'Edit', onEdit!),
                      const Spacer(),
                      if (onDelete != null)
                        _action(Icons.delete_outline_rounded, 'Delete',
                            onDelete!,
                            danger: true),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _tag(String text) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: AppColors.successBg,
          borderRadius: BorderRadius.circular(5),
        ),
        child: Text(text,
            style: AppTextStyles.overline.copyWith(color: AppColors.success)),
      );

  Widget _action(IconData icon, String label, VoidCallback onTap,
      {bool danger = false}) {
    final color = danger ? AppColors.error : AppColors.inkSecondary;
    return TextButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 16, color: color),
      label: Text(label,
          style: AppTextStyles.buttonSmall.copyWith(color: color)),
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        minimumSize: const Size(0, 34),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
    );
  }
}
