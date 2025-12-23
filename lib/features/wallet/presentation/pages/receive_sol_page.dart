import 'package:flutter/material.dart';
import 'package:sotalk/core/widgets/app_button.dart';
import 'package:sotalk/core/widgets/app_card.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/widgets/app_svg_icon.dart';
import '../../../../core/widgets/app_icon_button.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:compact_toast/compact_toast.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/adaptive/adaptive_scaffold.dart';

/// Receive SOL page - Modern compact design
class ReceiveSolPage extends StatelessWidget {
  final String walletAddress;
  final String? walletLabel;

  const ReceiveSolPage({
    super.key,
    required this.walletAddress,
    this.walletLabel,
  });

  void _copyAddress(BuildContext context) {
    Clipboard.setData(ClipboardData(text: walletAddress));
    CompactToast.success(
      context,
      message: 'Address copied',
      duration: const Duration(seconds: 1),
    );
  }

  void _shareAddress(BuildContext context) {
    // TODO: Implement share functionality
    CompactToast.info(context, message: 'Share feature coming soon');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AdaptiveScaffold(
      title: 'Receive',
      leading: AppIconButton(
        icon: const AppSvgIcon(iconName: AppIcons.arrowBack, size: 20),
        onPressed: () => context.pop(),
      ),
      actions: [
        AppIconButton(
          icon: const AppSvgIcon(iconName: AppIcons.share, size: 20),
          onPressed: () => _shareAddress(context),
        ),
      ],
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 10),

            // Main QR Card
            AppCard(
              backgroundColor: theme.colorScheme.surface.withValues(alpha: 0.5),
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  // QR Code with gradient border
                  Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      gradient: AppColors.solanaGradient,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      padding: const EdgeInsets.all(16),
                      child: QrImageView(
                        data: walletAddress,
                        version: QrVersions.auto,
                        size: 200,
                        backgroundColor: Colors.white,
                        eyeStyle: const QrEyeStyle(
                          eyeShape: QrEyeShape.circle,
                          color: AppColors.solanaPurple,
                        ),
                        dataModuleStyle: const QrDataModuleStyle(
                          dataModuleShape: QrDataModuleShape.circle,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Wallet Address Section
                  Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(
                              gradient: AppColors.solanaGradient,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Solana Address',
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Address with better formatting
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surface.withValues(
                            alpha: 0.3,
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: SelectableText(
                          walletAddress,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Action Buttons
                  Row(
                    children: [
                      Expanded(
                        child: AppButton(
                          icon: AppIcons.copy,
                          text: 'Copy',
                          onPressed: () => _copyAddress(context),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: AppButton.outline(
                          icon: AppIcons.share,
                          text: 'Share',
                          onPressed: () => _shareAddress(context),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Info Banner
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.warning.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: AppColors.warning.withValues(alpha: 0.2),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  AppSvgIcon(
                    iconName: AppIcons.infoOutline,
                    color: AppColors.warning,
                    size: 18,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Only send SOL and SPL tokens to this address',
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontSize: 12,
                        color: AppColors.warning,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
