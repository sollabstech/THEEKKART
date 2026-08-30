import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_empty_view.dart';
import '../../../core/widgets/app_error_view.dart';
import '../../../core/widgets/address_card.dart';
import '../../../core/widgets/skeletons.dart';
import '../../home/controllers/home_controller.dart';
import '../controllers/address_controller.dart';

class AddressView extends GetView<AddressController> {
  const AddressView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceAlt,
      appBar: AppBar(
        title: Text(controller.selectMode
            ? 'Select delivery address'
            : 'Saved addresses'),
      ),
      body: Obx(() {
        switch (controller.state.value) {
          case ViewState.loading:
            return const SkeletonList(itemCount: 4, item: ListTileSkeleton(lines: 3));
          case ViewState.error:
            return AppErrorView(onRetry: controller.load);
          case ViewState.ready:
            if (controller.addresses.isEmpty) {
              return AppEmptyView(
                icon: Icons.location_off_rounded,
                title: AppStrings.emptyAddressTitle,
                message: AppStrings.emptyAddressBody,
                ctaLabel: 'Add address',
                onCta: controller.addNew,
              );
            }
            return AnimationLimiter(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                itemCount: controller.addresses.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, i) {
                  final a = controller.addresses[i];
                  return AnimationConfiguration.staggeredList(
                    position: i,
                    duration: const Duration(milliseconds: 320),
                    child: SlideAnimation(
                      verticalOffset: 24,
                      child: FadeInAnimation(
                        child: AddressCard(
                          address: a,
                          selectable: controller.selectMode,
                          onTap: controller.selectMode
                              ? () => controller.select(a)
                              : () => controller.edit(a),
                          onEdit: controller.selectMode
                              ? null
                              : () => controller.edit(a),
                          onDelete: controller.selectMode
                              ? null
                              : () => controller.delete(a),
                          onSetDefault: controller.selectMode
                              ? null
                              : () => controller.setDefault(a),
                        ),
                      ),
                    ),
                  );
                },
              ),
            );
        }
      }),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: AppButton(
            label: 'Add a new address',
            icon: Icons.add_location_alt_rounded,
            variant: AppButtonVariant.secondary,
            onPressed: controller.addNew,
          ),
        ),
      ),
    );
  }
}
