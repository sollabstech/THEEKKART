import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../data/models/address_model.dart';
import '../controllers/add_address_controller.dart';

class AddAddressView extends GetView<AddAddressController> {
  const AddAddressView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(controller.isEditing ? 'Edit address' : 'Add address'),
      ),
      body: Form(
        key: controller.formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          children: [
            Obx(() => _locationButton()),
            const SizedBox(height: 20),
            _labelPicker(),
            const SizedBox(height: 18),
            AppTextField(
              controller: controller.addressCtrl,
              label: 'Full address',
              hint: 'House / flat no., building, street, area',
              prefixIcon: Icons.home_outlined,
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
              validator: controller.validateAddress,
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: controller.landmarkCtrl,
              label: 'Landmark (optional)',
              hint: 'e.g. near the water tank',
              prefixIcon: Icons.pin_drop_outlined,
              textCapitalization: TextCapitalization.sentences,
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: controller.pincodeCtrl,
              label: 'PIN code',
              hint: '6-digit PIN',
              prefixIcon: Icons.markunread_mailbox_outlined,
              keyboardType: TextInputType.number,
              maxLength: 6,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              validator: controller.validatePincode,
            ),
            const Divider(height: 32),
            Text('Who receives this order?', style: AppTextStyles.subtitle),
            const SizedBox(height: 12),
            AppTextField(
              controller: controller.receiverNameCtrl,
              label: 'Receiver name',
              prefixIcon: Icons.person_outline_rounded,
              textCapitalization: TextCapitalization.words,
              validator: controller.validateReceiverName,
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: controller.receiverPhoneCtrl,
              label: 'Receiver phone',
              prefixIcon: Icons.phone_outlined,
              keyboardType: TextInputType.phone,
              maxLength: 10,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              validator: controller.validateReceiverPhone,
            ),
            const SizedBox(height: 12),
            Obx(() => SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  value: controller.makeDefault.value,
                  activeThumbColor: AppColors.primary,
                  onChanged: (v) => controller.makeDefault.value = v,
                  title: Text('Set as default address',
                      style: AppTextStyles.bodyStrong),
                  subtitle: Text('Use this address for future orders',
                      style: AppTextStyles.caption),
                )),
            const SizedBox(height: 20),
            Obx(() => AppButton(
                  label: controller.isEditing
                      ? 'Save changes'
                      : 'Save address',
                  isLoading: controller.saving.value,
                  onPressed: controller.save,
                )),
          ],
        ),
      ),
    );
  }

  Widget _locationButton() {
    return InkWell(
      onTap: controller.locating.value ? null : controller.useCurrentLocation,
      borderRadius: BorderRadius.circular(AppTheme.radiusMd),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.primaryTint,
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            controller.locating.value
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2.4),
                  )
                : const Icon(Icons.my_location_rounded,
                    color: AppColors.primary, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    controller.locating.value
                        ? 'Getting your location…'
                        : 'Use my current location',
                    style: AppTextStyles.bodyStrong
                        .copyWith(color: AppColors.primary),
                  ),
                  Text('We only ask for this when you tap here',
                      style: AppTextStyles.caption),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _labelPicker() {
    return Obx(() => Row(
          children: AddressLabel.values.map((l) {
            final selected = controller.label.value == l;
            return Padding(
              padding: const EdgeInsets.only(right: 10),
              child: ChoiceChip(
                label: Text(l.display),
                selected: selected,
                onSelected: (_) => controller.label.value = l,
                showCheckmark: false,
                labelStyle: AppTextStyles.buttonSmall.copyWith(
                  color: selected ? Colors.white : AppColors.inkSecondary,
                ),
                selectedColor: AppColors.primary,
                backgroundColor: AppColors.surfaceAlt,
              ),
            );
          }).toList(),
        ));
  }
}
