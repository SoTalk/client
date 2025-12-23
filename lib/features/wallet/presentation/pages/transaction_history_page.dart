import 'package:flutter/material.dart';
import 'package:sotalk/core/widgets/app_button.dart';
import '../../../../core/widgets/app_svg_icon.dart';
import '../../../../core/widgets/app_icon_button.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sotalk/core/constants/app_icons.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_empty_state.dart';
import '../../../../core/widgets/adaptive/adaptive_scaffold.dart';
import '../../../../injection.dart';
import '../bloc/wallet_bloc.dart';
import '../bloc/wallet_event.dart';
import '../bloc/wallet_state.dart';
import '../widgets/transaction_tile.dart';

/// Transaction history page - Shows transaction list
class TransactionHistoryPage extends StatelessWidget {
  final String walletId;
  final String walletAddress;

  const TransactionHistoryPage({
    super.key,
    required this.walletId,
    required this.walletAddress,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          getIt<WalletBloc>()..add(LoadTransactionsEvent(walletId: walletId)),
      child: _TransactionHistoryView(
        walletId: walletId,
        walletAddress: walletAddress,
      ),
    );
  }
}

class _TransactionHistoryView extends StatelessWidget {
  final String walletId;
  final String walletAddress;

  const _TransactionHistoryView({
    required this.walletId,
    required this.walletAddress,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AdaptiveScaffold(
      title: 'Transaction History',
      actions: [
        AppIconButton(
          icon: AppSvgIcon(iconName: AppIcons.refresh, size: 20),
          onPressed: () {
            context.read<WalletBloc>().add(
              RefreshTransactionsEvent(walletId),
            );
          },
        ),
      ],
      body: BlocBuilder<WalletBloc, WalletState>(
        builder: (context, state) {
          if (state is TransactionsLoading) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 40,
                    height: 40,
                    child: CircularProgressIndicator(
                      strokeWidth: 3,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        AppColors.solanaPurple,
                      ),
                    ),
                  ),
                  AppSpacing.gapV16,
                  Text(
                    'Loading transactions...',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            );
          }

          if (state is TransactionsError) {
            return Center(
              child: Padding(
                padding: AppSpacing.paddingH24,
                child: Card(
                  child: Padding(
                    padding: AppSpacing.paddingH24,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: AppSpacing.paddingH12,
                          decoration: BoxDecoration(
                            color: theme.colorScheme.error.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: AppSvgIcon(
                            iconName: AppIcons.circleAlert,
                            size: 32,
                            color: theme.colorScheme.error,
                          ),
                        ),
                        AppSpacing.gapV16,
                        Text(
                          'Failed to load transactions',
                          style: theme.textTheme.titleLarge,
                        ),
                        AppSpacing.gapV8,
                        Text(
                          state.message,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        AppSpacing.gapV24,
                        AppButton(
                          icon: AppIcons.refresh,
                          text: 'Retry',
                          onPressed: () {
                            context.read<WalletBloc>().add(
                              RefreshTransactionsEvent(walletId),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }

          if (state is TransactionsLoaded) {
            if (state.transactions.isEmpty) {
              return AppEmptyState(
                icon: AppIcons.receiptText,
                title: 'No transactions yet',
                description: 'Your transaction history will appear here',
              );
            }

            return RefreshIndicator(
              onRefresh: () async {
                context.read<WalletBloc>().add(
                  RefreshTransactionsEvent(walletId),
                );
              },
              color: AppColors.solanaPurple,
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 16,
                ),
                itemCount: state.transactions.length,
                itemBuilder: (context, index) {
                  final transaction = state.transactions[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: TransactionTile(
                      transaction: transaction,
                      userWalletAddress: walletAddress,
                      onTap: () {
                        // TODO: Show transaction details
                      },
                    ),
                  );
                },
              ),
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }
}
