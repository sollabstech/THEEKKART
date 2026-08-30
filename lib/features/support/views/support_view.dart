import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_theme.dart';
import '../controllers/support_controller.dart';

class SupportView extends GetView<SupportController> {
  const SupportView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceAlt,
      appBar: AppBar(title: const Text('Support')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
        children: [
          Text('We’re here to help', style: AppTextStyles.h2),
          const SizedBox(height: 4),
          Text('Reach us any day, 8 AM – 10 PM.',
              style: AppTextStyles.bodySmall),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: _contactTile(
                  icon: Icons.call_rounded,
                  label: 'Call us',
                  color: AppColors.success,
                  onTap: controller.call,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _contactTile(
                  icon: Icons.chat_rounded,
                  label: 'WhatsApp',
                  color: const Color(0xFF25D366),
                  onTap: controller.whatsapp,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _contactTile(
            icon: Icons.mail_outline_rounded,
            label: 'Email ${controller.cfg.supportEmail}',
            color: AppColors.info,
            onTap: controller.email,
            wide: true,
          ),
          const SizedBox(height: 26),
          Text('Frequently asked', style: AppTextStyles.subtitle),
          const SizedBox(height: 8),
          ...controller.faqs.map((f) => _FaqTile(question: f.q, answer: f.a)),
        ],
      ),
    );
  }

  Widget _contactTile({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
    bool wide = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppTheme.radiusLg),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          mainAxisAlignment:
              wide ? MainAxisAlignment.start : MainAxisAlignment.center,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Text(label,
                  style: AppTextStyles.bodyStrong,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis),
            ),
          ],
        ),
      ),
    );
  }
}

class _FaqTile extends StatelessWidget {
  const _FaqTile({required this.question, required this.answer});
  final String question;
  final String answer;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(color: AppColors.border),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          shape: const Border(),
          tilePadding: const EdgeInsets.symmetric(horizontal: 14),
          childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
          title: Text(question, style: AppTextStyles.bodyStrong),
          iconColor: AppColors.primary,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Text(answer, style: AppTextStyles.bodySmall),
            ),
          ],
        ),
      ),
    );
  }
}
