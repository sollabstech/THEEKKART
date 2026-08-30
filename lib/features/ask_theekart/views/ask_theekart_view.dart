import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/utils/view_state.dart';
import '../../../data/models/item_request_model.dart';
import '../controllers/ask_theekart_controller.dart';

class AskTheekartView extends GetView<AskTheekartController> {
  const AskTheekartView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceAlt,
      appBar: AppBar(title: const Text('Ask THEEKKART')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: [
          _heroCard(),
          const SizedBox(height: 20),
          Form(
            key: controller.formKey,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  AppTextField(
                    controller: controller.titleCtrl,
                    label: 'What do you need?',
                    hint: 'e.g. Amul Taaza 1L, a specific medicine…',
                    prefixIcon: Icons.shopping_bag_outlined,
                    textCapitalization: TextCapitalization.sentences,
                    validator: controller.validateTitle,
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    controller: controller.descCtrl,
                    label: 'Description (optional)',
                    hint: 'Brand, size, quantity, or any details',
                    prefixIcon: Icons.notes_rounded,
                    maxLines: 3,
                    textCapitalization: TextCapitalization.sentences,
                  ),
                  const SizedBox(height: 16),
                  _imagePicker(),
                  const SizedBox(height: 20),
                  Obx(() => AppButton(
                        label: 'Submit request',
                        icon: Icons.send_rounded,
                        isLoading: controller.submitting.value,
                        onPressed: controller.submit,
                      )),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text('Your requests', style: AppTextStyles.subtitle),
          const SizedBox(height: 8),
          Obx(() => _requestsList()),
        ],
      ),
    );
  }

  Widget _heroCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: AppColors.navyGradient,
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.travel_explore_rounded,
              color: Colors.white, size: 28),
          const SizedBox(height: 10),
          Text("Can't find what you need?",
              style: AppTextStyles.h3.copyWith(color: Colors.white)),
          const SizedBox(height: 4),
          Text(
            'Tell us what you’re looking for and we’ll try to source it from a local shop near you.',
            style: AppTextStyles.caption.copyWith(color: Colors.white70),
          ),
        ],
      ),
    );
  }

  Widget _imagePicker() {
    return Obx(() {
      final file = controller.image.value;
      return GestureDetector(
        onTap: controller.pickImage,
        child: Container(
          height: file == null ? 96 : 160,
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppColors.surfaceAlt,
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            border: Border.all(
              color: AppColors.border,
              style: BorderStyle.solid,
            ),
            image: file == null
                ? null
                : DecorationImage(image: FileImage(file), fit: BoxFit.cover),
          ),
          child: file != null
              ? Align(
                  alignment: Alignment.topRight,
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: CircleAvatar(
                      backgroundColor: Colors.black54,
                      radius: 16,
                      child: IconButton(
                        icon: const Icon(Icons.close_rounded,
                            size: 16, color: Colors.white),
                        onPressed: () => controller.image.value = null,
                      ),
                    ),
                  ),
                )
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.add_a_photo_rounded,
                        color: AppColors.inkMuted),
                    const SizedBox(height: 6),
                    Text('Add a photo (optional)',
                        style: AppTextStyles.caption),
                  ],
                ),
        ),
      );
    });
  }

  Widget _requestsList() {
    switch (controller.listState.value) {
      case ViewState.loading:
        return const Padding(
          padding: EdgeInsets.all(16),
          child: Center(child: CircularProgressIndicator()),
        );
      case ViewState.error:
        return Text('Could not load your requests.',
            style: AppTextStyles.caption);
      case ViewState.ready:
        if (controller.myRequests.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              border: Border.all(color: AppColors.border),
            ),
            child: Text('No requests yet. Your submissions will appear here.',
                style: AppTextStyles.caption),
          );
        }
        return Column(
          children: controller.myRequests.map(_requestTile).toList(),
        );
    }
  }

  Widget _requestTile(ItemRequestModel r) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(r.title, style: AppTextStyles.bodyStrong),
                const SizedBox(height: 2),
                Text(Formatters.friendlyDate(r.createdAt),
                    style: AppTextStyles.caption),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.infoBg,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(r.status.label,
                style: AppTextStyles.overline.copyWith(color: AppColors.info)),
          ),
        ],
      ),
    );
  }
}
