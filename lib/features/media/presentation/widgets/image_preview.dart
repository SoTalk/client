import 'dart:io';
import '../../../../core/widgets/app_svg_icon.dart';
import '../../../../core/constants/app_icons.dart';

import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';

class ImagePreview extends StatelessWidget {
  final File? file;
  final String? url;
  final VoidCallback? onRemove;
  final double? width;
  final double? height;

  const ImagePreview({
    super.key,
    this.file,
    this.url,
    this.onRemove,
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMD),
          child: Container(
            width: width ?? 200,
            height: height ?? 200,
            decoration: BoxDecoration(
              color: AppColors.darkSurface,
              border: Border.all(color: AppColors.darkBorder),
              borderRadius: BorderRadius.circular(AppSpacing.radiusMD),
            ),
            child: _buildImage(),
          ),
        ),
        if (onRemove != null)
          Positioned(
            top: 8,
            right: 8,
            child: GestureDetector(
              onTap: onRemove,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: theme.colorScheme.scrim.withOpacity(0.5),
                  shape: BoxShape.circle,
                ),
                child: const AppSvgIcon(
                  iconName: AppIcons.close,
                  color: Colors.white, // Keep white for dark overlay
                  size: 16,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildImage() {
    if (file != null) {
      return Image.file(
        file!,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return const Center(
            child: AppSvgIcon(iconName: 
              AppIcons.brokenImage,
              color: AppColors.textSecondaryDark,
              size: 48,
            ),
          );
        },
      );
    } else if (url != null) {
      return Image.network(
        url!,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Center(
            child: CircularProgressIndicator(
              value: loadingProgress.expectedTotalBytes != null
                  ? loadingProgress.cumulativeBytesLoaded /
                        loadingProgress.expectedTotalBytes!
                  : null,
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) {
          return const Center(
            child: AppSvgIcon(iconName: 
              AppIcons.brokenImage,
              color: AppColors.textSecondaryDark,
              size: 48,
            ),
          );
        },
      );
    } else {
      return const Center(
        child: AppSvgIcon(iconName: 
          AppIcons.image,
          color: AppColors.textSecondaryDark,
          size: 48,
        ),
      );
    }
  }
}
