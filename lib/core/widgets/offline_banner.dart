import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../constants/app_strings.dart';
import '../controllers/connectivity_controller.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

/// Wraps the whole app; slides a thin "No internet connection" strip under the
/// status bar whenever connectivity drops, without pushing content around.
class OfflineBannerHost extends StatelessWidget {
  const OfflineBannerHost({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.of(context).padding.top;
    return Stack(
      children: [
        child,
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: Obx(() {
            final online =
                Get.find<ConnectivityController>().isOnline.value;
            return AnimatedSlide(
              duration: const Duration(milliseconds: 280),
              curve: Curves.easeOut,
              offset: online ? const Offset(0, -1) : Offset.zero,
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 220),
                opacity: online ? 0 : 1,
                child: Material(
                  color: AppColors.navy800,
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(16, topInset + 8, 16, 10),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.wifi_off_rounded,
                            size: 16, color: Colors.white),
                        const SizedBox(width: 8),
                        Text(
                          AppStrings.noInternetTitle,
                          style: AppTextStyles.caption
                              .copyWith(color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}
