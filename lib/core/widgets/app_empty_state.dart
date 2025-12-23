import 'package:flutter/material.dart';
import 'package:sotalk/core/widgets/app_button.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import 'app_svg_icon.dart';

/// Global empty state widget using shadcn_ui components
class AppEmptyState extends StatelessWidget {
  final String icon;
  final String title;
  final String description;
  final String? actionLabel;
  final VoidCallback? onAction;

  const AppEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.spacing24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AppSvgIcon(
              iconName: icon,
              size: 64,
              color: AppColors.textSecondaryDark,
            ),
            SizedBox(height: AppSpacing.spacing16),
            Text(
              title,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimaryDark,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: AppSpacing.spacing8),
            Text(
              description,
              style: TextStyle(
                fontSize: 14,
                color: AppColors.textSecondaryDark,
              ),
              textAlign: TextAlign.center,
            ),
            if (actionLabel != null && onAction != null) ...[
              SizedBox(height: AppSpacing.spacing24),
              AppButton(
                text: actionLabel!,
                onPressed: onAction,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
