import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../theme/app_colors.dart';

/// Network image with a shimmer placeholder and an on-brand fallback so a
/// missing image never shows a broken-icon or a blank box.
class CachedImage extends StatelessWidget {
  const CachedImage({
    super.key,
    required this.url,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.borderRadius,
    this.fallbackIcon = Icons.image_rounded,
  });

  final String? url;
  final BoxFit fit;
  final double? width;
  final double? height;
  final BorderRadius? borderRadius;
  final IconData fallbackIcon;

  @override
  Widget build(BuildContext context) {
    final radius = borderRadius ?? BorderRadius.zero;
    Widget child;

    if (url == null || url!.trim().isEmpty) {
      child = _fallback();
    } else {
      child = CachedNetworkImage(
        imageUrl: url!,
        fit: fit,
        width: width,
        height: height,
        fadeInDuration: const Duration(milliseconds: 250),
        placeholder: (_, _) => _shimmer(),
        errorWidget: (_, _, _) => _fallback(),
      );
    }

    return ClipRRect(
      borderRadius: radius,
      child: SizedBox(width: width, height: height, child: child),
    );
  }

  Widget _shimmer() => Shimmer.fromColors(
        baseColor: const Color(0xFFECEFF2),
        highlightColor: const Color(0xFFF7F8FA),
        child: Container(color: Colors.white),
      );

  Widget _fallback() => Container(
        color: AppColors.surfaceAlt,
        alignment: Alignment.center,
        child: Icon(fallbackIcon, color: AppColors.inkDisabled, size: 34),
      );
}
