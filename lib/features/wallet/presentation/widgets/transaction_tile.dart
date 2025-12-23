import 'package:flutter/material.dart';
import '../../../../core/widgets/app_svg_icon.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/constants/app_icons.dart';
import 'package:sotalk/core/theme/app_theme.dart';
import 'package:timeago/timeago.dart' as timeago;

import '../../domain/entities/transaction.dart';

/// Transaction tile widget - Shows transaction details
class TransactionTile extends StatelessWidget {
  final Transaction transaction;
  final String userWalletAddress;
  final VoidCallback onTap;

  const TransactionTile({
    super.key,
    required this.transaction,
    required this.userWalletAddress,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isSent = transaction.isSent(userWalletAddress);
    final isReceived = transaction.isReceived(userWalletAddress);
    final icon = _getTransactionIcon(isSent, isReceived);
    final color = _getTransactionColor(isSent, isReceived);

    return AppCard.outlined(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      backgroundColor: theme.colorScheme.surfaceContainer.withValues(alpha: 0.3),
      onTap: onTap,
      child: Row(
        children: [
          // Transaction icon - Modern with gradient
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              shape: BoxShape.circle,
              border: Border.all(
                color: color.withValues(alpha: 0.3),
                width: 1.5,
              ),
            ),
            child: Center(
              child: AppSvgIcon(iconName: icon, color: color, size: 20),
            ),
          ),
          const SizedBox(width: 12),
          // Transaction info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _getTransactionTitle(isSent, isReceived),
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      timeago.format(
                        transaction.blockTime ?? transaction.createdAt,
                      ),
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: _getStatusColor(
                          transaction.status,
                        ).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(
                          color: _getStatusColor(
                            transaction.status,
                          ).withValues(alpha: 0.3),
                          width: 1,
                        ),
                      ),
                      child: Text(
                        transaction.status.value.toUpperCase(),
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          color: _getStatusColor(transaction.status),
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Amount - More prominent
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${isSent ? '-' : '+'}${transaction.amountInSol.toStringAsFixed(4)}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'SOL',
                style: theme.textTheme.bodySmall?.copyWith(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _getTransactionIcon(bool isSent, bool isReceived) {
    if (isSent) return AppIcons.arrowUp;
    if (isReceived) return AppIcons.arrowDown;
    switch (transaction.type) {
      case TransactionType.swap:
        return AppIcons.swap;
      case TransactionType.stake:
        return AppIcons.accountBalance;
      case TransactionType.unstake:
        return AppIcons.removeCircleOutline;
      default:
        return AppIcons.receiptLong;
    }
  }

  Color _getTransactionColor(bool isSent, bool isReceived) {
    if (isSent) return AppColors.error;
    if (isReceived) return AppColors.success;
    return AppColors.primary;
  }

  String _getTransactionTitle(bool isSent, bool isReceived) {
    if (isSent) return 'Sent';
    if (isReceived) return 'Received';
    switch (transaction.type) {
      case TransactionType.swap:
        return 'Swap';
      case TransactionType.stake:
        return 'Staked';
      case TransactionType.unstake:
        return 'Unstaked';
      default:
        return 'Transaction';
    }
  }

  Color _getStatusColor(TransactionStatus status) {
    switch (status) {
      case TransactionStatus.confirmed:
        return AppColors.success;
      case TransactionStatus.pending:
        return AppColors.warning;
      case TransactionStatus.failed:
        return AppColors.error;
    }
  }
}
