import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/constants/app_colors.dart';

/// Unified offline media renderer handling both local JPEG/PNG studio photos
/// and crisp resolution-independent SVG illustrations gracefully.
class CoffeeMedia extends StatelessWidget {
  const CoffeeMedia({
    super.key,
    required this.assetPath,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
  });

  final String assetPath;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    final isSvg = assetPath.toLowerCase().endsWith('.svg');
    Widget content;
    if (isSvg) {
      content = SvgPicture.asset(
        assetPath,
        width: width,
        height: height,
        fit: fit,
        placeholderBuilder: (_) => _fallback(context),
      );
    } else {
      content = Image.asset(
        assetPath,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, __, ___) => _fallback(context),
      );
    }

    if (borderRadius != null) {
      return ClipRRect(borderRadius: borderRadius!, child: content);
    }
    return content;
  }

  Widget _fallback(BuildContext context) {
    return Container(
      width: width,
      height: height,
      color: AppColors.espressoBrown.withValues(alpha: 0.14),
      alignment: Alignment.center,
      child: const Icon(
        Icons.local_cafe_rounded,
        color: AppColors.coffeeBrown,
        size: 32,
      ),
    );
  }
}
