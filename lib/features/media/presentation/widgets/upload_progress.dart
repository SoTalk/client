import 'package:flutter/material.dart';
import 'package:sotalk/core/constants/app_icons.dart';
import 'package:sotalk/core/widgets/app_svg_icon.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';

class UploadProgress extends StatelessWidget {
  final double progress;
  final String fileName;
  final VoidCallback? onCancel;

  const UploadProgress({
    super.key,
    required this.progress,
    required this.fileName,
    this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: AppSpacing.paddingH16,
      decoration: BoxDecoration(
        color: AppColors.darkSurface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMD),
        border: Border.all(color: AppColors.darkBorder),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
               AppSvgIcon(
                iconName: AppIcons.cloudUpload,
                color: AppColors.solanaPurple,
              ),
              AppSpacing.gapH12,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Uploading',
                      style: AppTypography.bodyMedium.copyWith(
                        color: AppColors.textPrimaryDark,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      fileName,
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textSecondaryDark,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              if (onCancel != null)
                IconButton(
                  icon: const AppSvgIcon(iconName:AppIcons.close),
                  iconSize: 20,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  onPressed: onCancel,
                ),
            ],
          ),
          AppSpacing.gapV12,
          ClipRRect(
            borderRadius: BorderRadius.circular(AppSpacing.radiusSM),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: AppColors.darkBorder,
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppColors.solanaPurple,
              ),
              minHeight: 6,
            ),
          ),
          AppSpacing.gapV8,
          Text(
            '${(progress * 100).toStringAsFixed(0)}%',
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondaryDark,
            ),
          ),
        ],
      ),
    );
  }
}
