import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shimmer/shimmer.dart';
import 'package:sotalk/core/widgets/app_button.dart';
import 'package:sotalk/core/widgets/app_empty_state.dart';
import 'package:compact_toast/compact_toast.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/widgets/app_svg_icon.dart';
import '../../../../core/widgets/app_icon_button.dart';
import '../../../../core/widgets/adaptive/adaptive_scaffold.dart';
import '../../../../core/widgets/qr_scanner_page.dart';
import '../../../../injection.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/entities/wallet.dart';
import '../bloc/wallet_bloc.dart';
import '../bloc/wallet_event.dart';
import '../bloc/wallet_state.dart';
import '../widgets/balance_display.dart';
import '../widgets/wallet_card.dart';
import '../widgets/balance_display_shimmer.dart';
import '../widgets/wallet_card_shimmer.dart';
import '../widgets/section_header_shimmer.dart';
import '../widgets/transaction_tile.dart';

/// Wallet page - Shows wallet balance and tokens
class WalletPage extends StatelessWidget {
  const WalletPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<WalletBloc>()..add(const LoadWalletsEvent()),
      child: const _WalletView(),
    );
  }
}

class _WalletView extends StatefulWidget {
  const _WalletView();

  @override
  State<_WalletView> createState() => _WalletViewState();
}

class _WalletViewState extends State<_WalletView> {
  int _selectedTab = 0;

  /// Validate if string is a valid Solana address
  bool _isValidSolanaAddress(String address) {
    // Solana addresses are 32-44 characters, base58 encoded
    if (address.length < 32 || address.length > 44) return false;
    final base58Regex = RegExp(r'^[1-9A-HJ-NP-Za-km-z]+$');
    return base58Regex.hasMatch(address);
  }

  /// Open QR scanner to scan wallet address and navigate to send page
  void _openQrScanner(BuildContext context, Wallet? wallet) {
    if (wallet == null) {
      CompactToast.error(context, message: 'Please wait for wallet to load');
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => QrScannerPage(
          title: 'Scan Wallet Address',
          hint: 'Point your camera at a Solana wallet QR code',
          validator: _isValidSolanaAddress,
          onScanned: (address) {
            // Navigate to send page with scanned address
            context.push(
              '/wallet/send?wallet_id=${wallet.id}&wallet_address=${wallet.address}&balance=${wallet.balanceInSol}&recipient=$address',
            );
            CompactToast.success(
              context,
              message: 'Address scanned',
              duration: const Duration(seconds: 1),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AdaptiveScaffold(
      title: 'Wallet',

      body: BlocBuilder<WalletBloc, WalletState>(
        builder: (context, state) {
          if (state is WalletLoading) {
            return _buildShimmerLoading(theme);
          }

          if (state is WalletError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.error.withValues(
                              alpha: 0.1,
                            ),
                            shape: BoxShape.circle,
                          ),
                          child: AppSvgIcon(
                            iconName: AppIcons.errorOutline,
                            size: 28,
                            color: theme.colorScheme.error,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Failed to load wallet',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          state.message,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            fontSize: 13,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        AppButton(
                          size: AppButtonSize.small,
                          icon: AppIcons.refresh,
                          text: 'Retry',
                          onPressed: () {
                            context.read<WalletBloc>().add(
                              const RefreshWalletsEvent(),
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

          if (state is WalletsLoaded || state is WalletRefreshing) {
            final wallets = state is WalletsLoaded
                ? state.wallets
                : (state as WalletRefreshing).wallets;
            final defaultWallet = state is WalletsLoaded
                ? state.defaultWallet
                : wallets.firstOrNull;
            final recentTransactions = state is WalletsLoaded
                ? state.recentTransactions
                : <Transaction>[];
            final isLoadingTransactions = state is WalletsLoaded
                ? state.isLoadingTransactions
                : false;

            if (wallets.isEmpty || defaultWallet == null) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surfaceContainerHighest,
                          shape: BoxShape.circle,
                        ),
                        child: AppSvgIcon(
                          iconName: AppIcons.wallet,
                          size: 40,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'No wallet found',
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontSize: 18,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Create a wallet to get started',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontSize: 13,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              );
            }

            return Column(
              children: [
                // Top section - Balance and Actions
                SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: Column(
                    children: [
                      // Balance Display
                      BalanceDisplay(wallet: defaultWallet),
                      const SizedBox(height: 16),

                      // Quick Actions - Compact & Modern
                      Row(
                        children: [
                          Expanded(
                            child: _ActionButton(
                              icon: AppIcons.send,
                              label: 'Send',
                              isPrimary: true,
                              onPressed: () {
                                context.push(
                                  '/wallet/send?wallet_id=${defaultWallet.id}&wallet_address=${defaultWallet.address}&balance=${defaultWallet.balanceInSol}',
                                );
                              },
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _ActionButton(
                              icon: AppIcons.download,
                              label: 'Receive',
                              isPrimary: false,
                              onPressed: () {
                                context.push(
                                  '/wallet/receive?address=${defaultWallet.address}&label=${defaultWallet.label}',
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Custom tab bar with conversation style
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: theme.colorScheme.outline.withValues(alpha: 0.5),
                        width: 0.5,
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      _TabButton(
                        label: 'Assets',
                        count: defaultWallet.tokenBalances.length + 1,
                        isSelected: _selectedTab == 0,
                        onTap: () => setState(() => _selectedTab = 0),
                      ),
                      const SizedBox(width: 8),
                      _TabButton(
                        label: 'Recent',
                        isSelected: _selectedTab == 1,
                        onTap: () => setState(() => _selectedTab = 1),
                      ),
                    ],
                  ),
                ),

                // Tab content
                Expanded(
                  child: _selectedTab == 0
                      ? _buildAssetsTab(context, defaultWallet)
                      : _buildRecentActivityTab(
                          context,
                          defaultWallet,
                          recentTransactions,
                          isLoadingTransactions,
                        ),
                ),
              ],
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildShimmerLoading(ThemeData theme) {
    final baseColor = theme.colorScheme.surfaceContainerHighest.withValues(
      alpha: 0.3,
    );
    final highlightColor = theme.colorScheme.surfaceContainerHighest.withValues(
      alpha: 0.1,
    );

    return Column(
      children: [
        // Top section - Balance and Actions
        SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Column(
            children: [
              // Balance Display shimmer
              const BalanceDisplayShimmer(),
              const SizedBox(height: 16),

              // Quick Actions shimmer - matching real layout
              Row(
                children: [
                  // Send button shimmer (Primary)
                  Expanded(
                    child: Shimmer.fromColors(
                      baseColor: baseColor,
                      highlightColor: highlightColor,
                      child: Container(
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.solanaPurple,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Center(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              AppSvgIcon(
                                iconName: AppIcons.send,
                                size: 16,
                                color: Colors.white.withValues(alpha: 0.5),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Send',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white.withValues(alpha: 0.5),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  // Receive button shimmer (Secondary with border)
                  Expanded(
                    child: Shimmer.fromColors(
                      baseColor: baseColor,
                      highlightColor: highlightColor,
                      child: Container(
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.transparent,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: theme.colorScheme.outline.withValues(
                              alpha: 0.3,
                            ),
                            width: 1,
                          ),
                        ),
                        child: Center(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              AppSvgIcon(
                                iconName: AppIcons.download,
                                size: 16,
                                color: theme.colorScheme.onSurface.withValues(
                                  alpha: 0.3,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Receive',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: theme.colorScheme.onSurface.withValues(
                                    alpha: 0.3,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        // Tab bar shimmer
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: theme.colorScheme.outline.withValues(alpha: 0.5),
                width: 0.5,
              ),
            ),
          ),
          child: Row(
            children: [
              // Assets tab shimmer (selected)
              Shimmer.fromColors(
                baseColor: baseColor,
                highlightColor: highlightColor,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.solanaPurple.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: AppColors.solanaPurple.withValues(alpha: 0.3),
                      width: 1.5,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Assets',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.solanaPurple.withValues(alpha: 0.5),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.solanaPurple.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          '0',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Colors.white.withValues(alpha: 0.5),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Recent tab shimmer (unselected)
              Shimmer.fromColors(
                baseColor: baseColor,
                highlightColor: highlightColor,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: theme.colorScheme.outline.withValues(alpha: 0.3),
                      width: 1,
                    ),
                  ),
                  child: Text(
                    'Recent',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: theme.colorScheme.onSurfaceVariant.withValues(
                        alpha: 0.3,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        // Tab content shimmer
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: const [
              // Wallet cards shimmer (3 items)
              WalletCardShimmer(),
              SizedBox(height: 10),
              WalletCardShimmer(),
              SizedBox(height: 10),
              WalletCardShimmer(),
            ],
          ),
        ),
      ],
    );
  }

  // Build Assets Tab Content
  Widget _buildAssetsTab(BuildContext context, Wallet defaultWallet) {
    return RefreshIndicator(
      onRefresh: () async {
        context.read<WalletBloc>().add(const RefreshWalletsEvent());
      },
      color: AppColors.solanaPurple,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // SOL Balance Card
          WalletCard(
            symbol: 'SOL',
            name: 'Solana',
            balance: defaultWallet.balanceInSol,
            logoUrl: null,
            priceUsd: null,
            onTap: () {
              // TODO: Show SOL details
            },
          ),

          // Token Balance Cards
          ...defaultWallet.tokenBalances.entries.map((entry) {
            final token = entry.value;
            return Padding(
              padding: const EdgeInsets.only(top: 10),
              child: WalletCard(
                symbol: token.symbol,
                name: token.name,
                balance: token.balanceInTokens,
                logoUrl: token.logoUrl,
                priceUsd: token.priceUsd,
                onTap: () {
                  // TODO: Show token details
                },
              ),
            );
          }).toList(),

          // Empty state for no tokens
          if (defaultWallet.tokenBalances.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: AppEmptyState(
                icon: AppIcons.wallet,
                title: 'No tokens yet',
                description: 'Your SPL tokens will appear here',
              ),
            ),
        ],
      ),
    );
  }

  // Build Recent Activity Tab Content
  Widget _buildRecentActivityTab(
    BuildContext context,
    Wallet defaultWallet,
    List<Transaction> recentTransactions,
    bool isLoadingTransactions,
  ) {
    if (isLoadingTransactions) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: AppColors.solanaPurple,
          ),
        ),
      );
    }

    if (recentTransactions.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: AppEmptyState(
            icon: AppIcons.receipt,
            title: 'No recent transactions',
            description: 'Your transaction history will appear here',
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        context.read<WalletBloc>().add(const RefreshWalletsEvent());
      },
      color: AppColors.solanaPurple,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: recentTransactions.length,
        separatorBuilder: (context, index) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final transaction = recentTransactions[index];
          return TransactionTile(
            transaction: transaction,
            userWalletAddress: defaultWallet.address,
            onTap: () {
              context.push(
                '/wallet/transaction?id=${transaction.id}&signature=${transaction.signature}',
              );
            },
          );
        },
      ),
    );
  }
}

// Custom Tab Button Widget (Conversation Style)
class _TabButton extends StatelessWidget {
  final String label;
  final int? count;
  final bool isSelected;
  final VoidCallback onTap;

  const _TabButton({
    required this.label,
    this.count,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.solanaPurple.withValues(alpha: 0.1)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected
                ? AppColors.solanaPurple
                : theme.colorScheme.outline.withValues(alpha: 0.3),
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected
                    ? AppColors.solanaPurple
                    : theme.colorScheme.onSurfaceVariant,
              ),
            ),
            if (count != null) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.solanaPurple
                      : theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  '$count',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: isSelected
                        ? Colors.white
                        : theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// Modern Action Button Widget
class _ActionButton extends StatelessWidget {
  final String icon;
  final String label;
  final bool isPrimary;
  final VoidCallback onPressed;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.isPrimary,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return AppButton(
      onPressed: onPressed,
      size: AppButtonSize.small,
      icon: icon,
      text: label,
      backgroundColor: isPrimary ? null : Colors.transparent,
    );
  }
}
