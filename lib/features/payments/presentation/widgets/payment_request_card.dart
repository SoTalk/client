import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_badge.dart';
import '../../../../core/widgets/app_svg_icon.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/payment_request.dart';

class PaymentRequestCard extends StatelessWidget {
  final PaymentRequest payment;
  final VoidCallback? onAccept;
  final VoidCallback? onReject;
  final bool isCurrentUser;

  const PaymentRequestCard({
    super.key,
    required this.payment,
    this.onAccept,
    this.onReject,
    this.isCurrentUser = false,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard.outlined(
      padding: EdgeInsets.zero,
      backgroundColor: AppColors.darkSurface,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header
          Padding(
            padding: EdgeInsets.all(AppSpacing.spacing16),
            child: Row(
              children: [
                Container(
                  padding: AppSpacing.paddingH8,
                  decoration: BoxDecoration(
                    gradient: AppColors.solanaGradient,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusSM),
                  ),
                  child: AppSvgIcon(
                    iconName: AppIcons.payments,
                    size: AppSpacing.iconSizeMD,
                    color: AppColors.white,
                  ),
                ),
                AppSpacing.gapH12,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isCurrentUser ? 'Payment Sent' : 'Payment Request',
                        style: AppTypography.bodyLarge.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimaryDark,
                        ),
                      ),
                      Text(
                        _formatDate(payment.createdAt),
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textSecondaryDark,
                        ),
                      ),
                    ],
                  ),
                ),
                _buildStatusBadge(),
              ],
            ),
          ),

          // Divider
          Divider(color: AppColors.darkBorder, height: 1),

          // Content
          Padding(
            padding: EdgeInsets.all(AppSpacing.spacing16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Amount
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Amount',
                      style: AppTypography.bodyMedium.copyWith(
                        color: AppColors.textSecondaryDark,
                      ),
                    ),
                    Text(
                      '${payment.amountInSol.toStringAsFixed(4)} SOL',
                      style: AppTypography.h3.copyWith(
                        color: AppColors.textPrimaryDark,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),

                // Message
                if (payment.message.isNotEmpty) ...[
                  AppSpacing.gapV12,
                  Text(
                    payment.message,
                    style: AppTypography.bodyMedium.copyWith(
                      color: AppColors.textPrimaryDark,
                    ),
                  ),
                ],

                // Transaction Signature
                if (payment.transactionSignature != null) ...[
                  AppSpacing.gapV12,
                  Row(
                    children: [
                      AppSvgIcon(
                        iconName: AppIcons.checkCircle,
                        size: AppSpacing.iconSizeSM,
                        color: AppColors.success,
                      ),
                      AppSpacing.gapH8,
                      Expanded(
                        child: Text(
                          'TX: ${payment.transactionSignature!.substring(0, 8)}...${payment.transactionSignature!.substring(payment.transactionSignature!.length - 8)}',
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.textSecondaryDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),

          // Footer with action buttons
          if (payment.isPending && !isCurrentUser) ...[
            Divider(color: AppColors.darkBorder, height: 1),
            Padding(
              padding: EdgeInsets.all(AppSpacing.spacing16),
              child: Row(
                children: [
                  Expanded(
                    child: AppButton.outline(
                      text: 'Reject',
                      onPressed: onReject,
                    ),
                  ),
                  AppSpacing.gapH12,
                  Expanded(
                    child: AppButton(
                      text: 'Accept',
                      onPressed: onAccept,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatusBadge() {
    Color backgroundColor;
    Color textColor;
    String text;

    switch (payment.status) {
      case PaymentStatus.completed:
        backgroundColor = AppColors.success;
        textColor = Colors.white;
        text = 'Completed';
        break;
      case PaymentStatus.pending:
        backgroundColor = AppColors.warning;
        textColor = Colors.white;
        text = 'Pending';
        break;
      case PaymentStatus.rejected:
        backgroundColor = AppColors.error;
        textColor = Colors.white;
        text = 'Rejected';
        break;
      case PaymentStatus.expired:
        backgroundColor = AppColors.textSecondaryDark;
        textColor = Colors.white;
        text = 'Expired';
        break;
      case PaymentStatus.failed:
        backgroundColor = AppColors.error;
        textColor = Colors.white;
        text = 'Failed';
        break;
      case PaymentStatus.accepted:
        backgroundColor = AppColors.solanaPurple;
        textColor = Colors.white;
        text = 'Accepted';
        break;
    }

    return AppBadge(
      backgroundColor: backgroundColor,
      child: Text(
        text,
        style: TextStyle(
          color: textColor,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inMinutes < 1) {
      return 'Just now';
    } else if (diff.inHours < 1) {
      return '${diff.inMinutes}m ago';
    } else if (diff.inDays < 1) {
      return '${diff.inHours}h ago';
    } else if (diff.inDays < 7) {
      return '${diff.inDays}d ago';
    } else {
      return DateFormat('MMM d, y').format(date);
    }
  }
}
